#!/usr/bin/env bash
# Packages a DIY build, pushes the branch and tag to Gitee, and publishes a
# release with the disk image attached.
#
# Usage:
#   GITEE_TOKEN=xxxxx bash scripts/release-gitee.sh [options]
#
# Options:
#   --build N        Build number. Defaults to one above the newest diy tag.
#   --tag NAME       Release tag. Defaults to v<version>-diy.<build>.
#   --notes FILE     Release body. Defaults to a generated summary.
#   --dmg PATH       Reuse an existing image instead of packaging.
#   --skip-package   Package is already present under --out.
#   --out DIR        Where the image lives. Defaults to ~/StatusTrio-DIY-releases.
#   --remote NAME    Git remote holding the Gitee repo. Defaults to gitee.
#   --branches       Also push every local branch (default: current branch only).
#   --dry-run        Print the plan and stop before any network write.
#
# The token is read from GITEE_TOKEN and never written to disk or to git config.
set -euo pipefail

ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
PLIST_BUDDY=/usr/libexec/PlistBuddy
API=https://gitee.com/api/v5
REMOTE=gitee
OUT_DIR="$HOME/StatusTrio-DIY-releases"
BUILD=""
TAG=""
NOTES_FILE=""
DMG_OVERRIDE=""
SKIP_PACKAGE=0
PUSH_ALL_BRANCHES=0
DRY_RUN=0

usage() {
    sed -n '2,26p' "${BASH_SOURCE[0]}" | sed 's/^# \{0,1\}//'
}

while [[ $# -gt 0 ]]; do
    case "$1" in
        --build) BUILD="${2:-}"; shift 2 ;;
        --tag) TAG="${2:-}"; shift 2 ;;
        --notes) NOTES_FILE="${2:-}"; shift 2 ;;
        --dmg) DMG_OVERRIDE="${2:-}"; shift 2 ;;
        --out) OUT_DIR="${2:-}"; shift 2 ;;
        --remote) REMOTE="${2:-}"; shift 2 ;;
        --skip-package) SKIP_PACKAGE=1; shift ;;
        --branches) PUSH_ALL_BRANCHES=1; shift ;;
        --dry-run) DRY_RUN=1; shift ;;
        -h|--help) usage; exit 0 ;;
        *) echo "Error: unknown argument $1" >&2; usage >&2; exit 2 ;;
    esac
done

cd "$ROOT"
VERSION="$("$PLIST_BUDDY" -c 'Print :CFBundleShortVersionString' Support/Info.plist)"
BASE_BUILD="$("$PLIST_BUDDY" -c 'Print :CFBundleVersion' Support/Info.plist)"
BRANCH="$(git rev-parse --abbrev-ref HEAD)"
HEAD_SHA="$(git rev-parse HEAD)"

# MARK: - Preflight

if [[ -n "$(git status --porcelain)" ]]; then
    echo "Error: working tree is dirty; commit or stash before releasing." >&2
    git status --short >&2
    exit 1
fi
if ! git remote get-url "$REMOTE" >/dev/null 2>&1; then
    echo "Error: git remote '$REMOTE' is missing. Add it before releasing." >&2
    exit 1
fi
REMOTE_URL="$(git remote get-url "$REMOTE")"
REMOTE_URL="${REMOTE_URL%.git}"
case "$REMOTE_URL" in
    *gitee.com[:/]*) ;;
    *) echo "Error: remote '$REMOTE' ($REMOTE_URL) is not a Gitee repository." >&2; exit 1 ;;
esac
# Handles both https://gitee.com/<owner>/<repo> and git@gitee.com:<owner>/<repo>.
REPO_PATH="${REMOTE_URL#*gitee.com}"
REPO_PATH="${REPO_PATH#:}"
REPO_PATH="${REPO_PATH#/}"
OWNER="${REPO_PATH%%/*}"
REPO="${REPO_PATH#*/}"
if [[ -z "$OWNER" || -z "$REPO" || "$REPO" == */* ]]; then
    echo "Error: cannot parse owner/repo from $REMOTE_URL." >&2
    exit 1
fi

if [[ -z "$BUILD" ]]; then
    # Prefer what is already published: rebuilding over a released number would
    # make the tag collide at push time.
    REMOTE_TAG_BUILD="$(GIT_TERMINAL_PROMPT=0 curl -sS --max-time 20 \
        "$API/repos/$OWNER/$REPO/releases?per_page=100" 2>/dev/null \
        | python3 -c 'import json,re,sys
try:
    tags = [r.get("tag_name","") for r in json.load(sys.stdin)]
except Exception:
    tags = []
nums = [int(m.group(1)) for t in tags for m in [re.search(r"-diy\.(\d+)$", t)] if m]
print(max(nums) if nums else 0)' 2>/dev/null || echo 0)"
    LOCAL_TAG_BUILD="$(git tag --list 'v*-diy.*' \
        | sed -n 's/.*-diy\.\([0-9][0-9]*\)$/\1/p' | sort -n | tail -1)"
    LATEST_TAG_BUILD=$(( ${REMOTE_TAG_BUILD:-0} > ${LOCAL_TAG_BUILD:-0} ? REMOTE_TAG_BUILD : LOCAL_TAG_BUILD ))
    BUILD=$(( ${LATEST_TAG_BUILD:-0} > BASE_BUILD ? LATEST_TAG_BUILD : BASE_BUILD ))
    BUILD=$(( BUILD + 1 ))
fi
if [[ ! "$BUILD" =~ ^[1-9][0-9]{0,8}$ ]]; then
    echo "Error: build number must be a positive integer, got '$BUILD'." >&2
    exit 2
fi
if (( BUILD <= BASE_BUILD )); then
    echo "Error: build $BUILD must be greater than the base build $BASE_BUILD." >&2
    exit 2
fi

TAG="${TAG:-v$VERSION-diy.$BUILD}"
if git rev-parse -q --verify "refs/tags/$TAG" >/dev/null; then
    echo "Error: tag $TAG already exists locally." >&2
    exit 2
fi
if [[ -n "$(GIT_TERMINAL_PROMPT=0 git ls-remote --tags "$REMOTE" "refs/tags/$TAG" 2>/dev/null)" ]]; then
    echo "Error: tag $TAG already exists on $REMOTE; pick another build number." >&2
    exit 2
fi

ARCH="$(uname -m)"
DMG="${DMG_OVERRIDE:-$OUT_DIR/Status-Trio-DIY-$VERSION-$BUILD-$ARCH.dmg}"

echo "Repository : $OWNER/$REPO (remote $REMOTE)"
echo "Branch     : $BRANCH @ ${HEAD_SHA:0:8}"
echo "Version    : $VERSION ($BUILD)"
echo "Tag        : $TAG"
echo "Image      : $DMG"

if (( DRY_RUN )); then
    echo "Dry run: no package, push, tag or release was written."
    exit 0
fi

if [[ -z "${GITEE_TOKEN:-}" ]]; then
    echo "Error: set GITEE_TOKEN to a Gitee personal access token with 'projects' scope." >&2
    exit 1
fi

api() { # method path [extra curl args...] — form-encoded call with the token
    local method="$1" path="$2"; shift 2
    curl -sS --fail-with-body --max-time "${CURL_TIMEOUT:-300}" -X "$method" "$API$path" \
        --data-urlencode "access_token=$GITEE_TOKEN" "$@"
}

api_upload() { # path file — multipart call; the token travels as a form field
    local path="$1" file="$2"
    curl -sS --fail-with-body --max-time "${CURL_TIMEOUT:-300}" -X POST "$API$path" \
        -F "access_token=$GITEE_TOKEN" -F "file=@$file"
}

# MARK: - Package

if [[ ! -f "$DMG" ]]; then
    if (( SKIP_PACKAGE )); then
        echo "Error: $DMG does not exist and --skip-package was given." >&2
        exit 1
    fi
    echo "==> Packaging"
    STATUS_TRIO_DIY_REUSE_MOBILE_BATTERY="${STATUS_TRIO_DIY_REUSE_MOBILE_BATTERY:-0}" \
        PATH="$PATH" bash scripts/package-diy.sh "$BUILD" "$(dirname "$DMG")"
fi
if [[ ! -f "$DMG" ]]; then
    echo "Error: packaging did not produce $DMG." >&2
    exit 1
fi
SHA256="$(shasum -a 256 "$DMG" | awk '{print $1}')"
SIZE_MB="$(du -m "$DMG" | awk '{print $1}')"
echo "==> Image ok: ${SIZE_MB} MB sha256=$SHA256"

# MARK: - Push branch and tag

# Keep every mirror in step: the release is useless if GitHub still points at
# the previous commit. push-all verifies both ends and repairs the laggard.
push_out() {
    if [[ -x scripts/push-all.sh ]]; then
        bash scripts/push-all.sh --branch "$BRANCH" "$@"
    elif (( PUSH_ALL_BRANCHES )); then
        git push "$REMOTE" --all
    else
        git push "$REMOTE" "$BRANCH:$BRANCH" "$@"
    fi
}

echo "==> Pushing $BRANCH"
push_out

echo "==> Tagging $TAG"
git tag -a "$TAG" -m "Status Trio DIY $VERSION ($BUILD)"
echo "==> Pushing tags"
push_out --tags

# MARK: - Release

if [[ -n "$NOTES_FILE" ]]; then
    BODY="$(cat "$NOTES_FILE")"
else
    PREVIOUS_TAG="$(git tag --list 'v*-diy.*' --sort=-creatordate | sed -n '2p')"
    if [[ -n "$PREVIOUS_TAG" ]]; then
        CHANGES="$(git log --no-merges --pretty='- %s' "$PREVIOUS_TAG..HEAD" | head -40)"
        SINCE="上一版 $PREVIOUS_TAG 之后的变化："
    else
        CHANGES="$(git log --no-merges --pretty='- %s' -20 HEAD)"
        SINCE="最近提交："
    fi
    BODY="## Status Trio DIY $VERSION ($BUILD)

$SINCE
$CHANGES

### 安装
1. 下载下方 \`$(basename "$DMG")\`
2. 拖入「应用程序」；首次打开若被拦截，右键 → 打开
3. 仅 Apple Silicon；Ad-hoc 签名，未公证

### 校验
- SHA-256: \`$SHA256\`
- 分支 \`$BRANCH\` @ \`${HEAD_SHA:0:8}\`"
fi

echo "==> Creating release $TAG"
RELEASE_JSON="$(api POST "/repos/$OWNER/$REPO/releases" \
    --data-urlencode "tag_name=$TAG" \
    --data-urlencode "name=Status Trio DIY $VERSION ($BUILD)" \
    --data-urlencode "target_commitish=$HEAD_SHA" \
    --data-urlencode "prerelease=false" \
    --data-urlencode "body=$BODY")"
RELEASE_ID="$(printf '%s' "$RELEASE_JSON" | python3 -c 'import json,sys; print(json.load(sys.stdin).get("id",""))')"
if [[ -z "$RELEASE_ID" ]]; then
    echo "Error: release creation returned no id: $RELEASE_JSON" >&2
    exit 1
fi

echo "==> Uploading image"
api_upload "/repos/$OWNER/$REPO/releases/$RELEASE_ID/attach_files" "$DMG" >/dev/null

cat <<EOF

Released $TAG
  page      https://gitee.com/$OWNER/$REPO/releases/tag/$TAG
  download  https://gitee.com/$OWNER/$REPO/releases/download/$TAG/$(basename "$DMG")
  sha256    $SHA256
EOF
