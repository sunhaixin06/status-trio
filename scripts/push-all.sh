#!/usr/bin/env bash
# Pushes the current branch to every configured mirror: GitHub (origin) and
# Gitee (gitee). `origin` carries a second push URL, so one push already fans
# out; this script verifies both ends afterwards and repairs any that lagged.
#
# Usage:
#   bash scripts/push-all.sh [options]
#
# Options:
#   --branch NAME   Branch to push. Defaults to the current one.
#   --tags          Also push this repository's tags.
#   --if-ahead      Exit 0 silently when every mirror already has the commit.
#   --dry-run       Show what would be pushed without writing.
#   --remote NAME   Extra remote to include. Repeatable. Defaults to origin,gitee.
#
# Exit status: 0 when every mirror ends up on the local commit, 1 otherwise.
set -euo pipefail

ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
BRANCH=""
PUSH_TAGS=0
IF_AHEAD=0
DRY_RUN=0
REMOTES=()

usage() {
    sed -n '2,18p' "${BASH_SOURCE[0]}" | sed 's/^# \{0,1\}//'
}

while [[ $# -gt 0 ]]; do
    case "$1" in
        --branch) BRANCH="${2:-}"; shift 2 ;;
        --tags) PUSH_TAGS=1; shift ;;
        --if-ahead) IF_AHEAD=1; shift ;;
        --dry-run) DRY_RUN=1; shift ;;
        --remote) REMOTES+=("${2:-}"); shift 2 ;;
        -h|--help) usage; exit 0 ;;
        *) echo "Error: unknown argument $1" >&2; usage >&2; exit 2 ;;
    esac
done

cd "$ROOT"
BRANCH="${BRANCH:-$(git rev-parse --abbrev-ref HEAD)}"
if [[ "$BRANCH" == "HEAD" ]]; then
    echo "Error: detached HEAD; pass --branch." >&2
    exit 2
fi
SHA="$(git rev-parse "$BRANCH")"

if (( ${#REMOTES[@]} == 0 )); then
    REMOTES=(origin gitee)
fi
# Keep only remotes that actually exist, preserving order.
ACTIVE=()
for remote in "${REMOTES[@]}"; do
    if git remote get-url "$remote" >/dev/null 2>&1; then
        ACTIVE+=("$remote")
    fi
done
if (( ${#ACTIVE[@]} == 0 )); then
    echo "Error: none of the requested remotes exist (${REMOTES[*]})." >&2
    exit 1
fi

remote_sha() { # remote -> sha of the branch there, empty when missing
    GIT_TERMINAL_PROMPT=0 git ls-remote --heads "$1" "refs/heads/$BRANCH" 2>/dev/null \
        | awk '{print $1}' | head -1
}

BEHIND=()
for remote in "${ACTIVE[@]}"; do
    if [[ "$(remote_sha "$remote")" != "$SHA" ]]; then
        BEHIND+=("$remote")
    fi
done

if (( ${#BEHIND[@]} == 0 )); then
    if (( IF_AHEAD )); then
        exit 0
    fi
    echo "$BRANCH is already on $SHA at: ${ACTIVE[*]}"
    if (( ! PUSH_TAGS )); then exit 0; fi
fi

if (( DRY_RUN )); then
    echo "Would push $BRANCH ($SHA) to: ${BEHIND[*]:-none}"
    if (( PUSH_TAGS )); then echo "Would push tags to: ${ACTIVE[*]}"; fi
    exit 0
fi

# One push covers every URL registered on a remote, so `origin` (GitHub plus
# its Gitee push URL) lands both mirrors in a single transfer. A later remote
# whose URLs are already covered is skipped instead of pushed twice.
PUSHED_URLS=()
for remote in "${BEHIND[@]}"; do
    URLS=()
    while IFS= read -r url; do
        [[ -n "$url" ]] && URLS+=("$url")
    done < <(git remote get-url --push --all "$remote")
    COVERED=1
    for url in "${URLS[@]}"; do
        [[ " ${PUSHED_URLS[*]:-} " == *" $url "* ]] || COVERED=0
    done
    if (( COVERED )) && (( ${#PUSHED_URLS[@]} > 0 )); then
        echo "==> $remote already covered by an earlier push"
        continue
    fi
    echo "==> Pushing $BRANCH to $remote"
    if ! GIT_TERMINAL_PROMPT=0 git push "$remote" "$BRANCH:$BRANCH"; then
        echo "Error: $remote rejected the push." >&2
        exit 1
    fi
    PUSHED_URLS+=("${URLS[@]}")
done

if (( PUSH_TAGS )); then
    for remote in "${ACTIVE[@]}"; do
        echo "==> Pushing tags to $remote"
        GIT_TERMINAL_PROMPT=0 git push "$remote" --tags || {
            echo "Error: $remote rejected the tags." >&2
            exit 1
        }
    done
fi

# A push URL can be misconfigured in ways git reports as success for one target
# only; read both ends back instead of trusting the exit code alone.
FAILED=0
for remote in "${ACTIVE[@]}"; do
    if [[ "$(remote_sha "$remote")" == "$SHA" ]]; then
        echo "ok   $remote -> ${SHA:0:8}"
    else
        echo "FAIL $remote is at $(remote_sha "$remote" | cut -c1-8), expected ${SHA:0:8}" >&2
        FAILED=1
    fi
done
exit "$FAILED"
