# Local development builds

Run `bash scripts/build-dev-app.sh release open` to build the isolated developer app at `dist-dev/Status Trio Dev.app`. The developer bundle identifier and output location remain separate from production, and the build disables production Sparkle updates.

By default, the script runs `security find-identity -v -p codesigning` and selects the SHA-1 only when exactly one valid `Developer ID Application` identity is available. No match or multiple matches stop the build with an instruction to choose explicitly; the script never falls back silently to Apple Development or ad-hoc signing.

Set `CODE_SIGN_IDENTITY` to choose an identity by SHA-1 or signing name. Set it to `-` only when an ad-hoc developer build is intentional. `codesign` may still show a keychain authorization prompt; the build does not suppress or bypass that prompt.

## Local DIY package

The DIY build keeps its own bundle ID and the three status-strip layouts
(compact row, three cells, dual link capsules) drawn in the menu bar and the
Dock. The default version in `Support/Info.plist` follows the upstream source
baseline; use a higher build number for local DIY packages. The upstream
appcast is not used or updated by this process.

The current DIY baseline follows upstream `main` at `4a735f1ee` (1.13.1): the DIY
strip is kept on top of the CPU-frequency and weighted-core readings, the
per-read purgeable memory snapshots, the sleep-control readback checks, the
settings window width floor and reset, the input-source letter case, and the
search entries that now target the ring controls. The DIY footer supports memory
pressure as a measured percentage in all three styles, and the main-icon slot can
show the main icon, nothing, or one of the rings. The four hardware panel meters
keep their linear tracks; split progress fills from the center. Build 139 adds
an `appIconPlacement` projection to exported settings for older builds, without
replacing the three independent visibility switches on import.

After local verification (`bash scripts/verify-local.sh full`), run
`bash scripts/package-diy.sh 139 ./dist/diy` to create
`dist/diy/Status-Trio-DIY-1.13.1-139-<architecture>.dmg`. For a later local package,
choose a build number above both `CFBundleVersion` and the installed DIY build. The script
ad-hoc signs the app, checks its identity, version, architecture and disabled
updater, and verifies the disk image. It does not open or install the app,
publish a release, or notarize the package. The privileged Low Power Mode helper
is not usable with an ad-hoc signature.

`scripts/release-gitee.sh` wraps packaging and publishing: it refuses to run on a
dirty tree or a build number already released, pushes the branch to both mirrors,
pushes the tag, creates the release and attaches the DMG. It reads `GITEE_TOKEN`
from the environment and never writes the token to disk.

On a machine without Homebrew, put the supported native build tools on `PATH`
and set `MOBILE_BATTERY_TOOLCHAIN_SOURCE=local` for both verification and packaging.
When a pinned source download is unavailable, set `STATUS_TRIO_DIY_REUSE_MOBILE_BATTERY=1`
to reuse the existing local MobileBattery package in `.build/mobile-battery/package`.
The same flag selects the isolated DIY bundle identity in `verify-local.sh full`.
Use only a trusted local build. This checks the manifest and reviewed licenses,
then re-signs and verifies the bundled helper; it is not a fresh helper build
and is not available for upstream releases.
