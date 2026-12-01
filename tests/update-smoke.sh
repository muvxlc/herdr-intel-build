#!/bin/bash
set -euo pipefail

cd "$(dirname "$0")/.."
bundle=${1:-$HOME/Applications/Herdr.app}
version=$("$bundle/Contents/MacOS/Herdr" --version)
export FIXTURE_TAG="v${version#herdr-app }"
FIXTURE_DIR=$(mktemp -d "${TMPDIR:-/tmp}/herdr-update-test.XXXXXXXX")
export FIXTURE_DIR
trap 'rm -rf -- "$FIXTURE_DIR"' EXIT
export HERDR_APPLICATIONS_DIR="$FIXTURE_DIR/Applications"
zip=Herdr-macos-x86_64.zip
ditto -c -k --sequesterRsrc --keepParent "$bundle" "$FIXTURE_DIR/$zip"
(cd "$FIXTURE_DIR" && shasum -a 256 "$zip" > "$zip.sha256")

curl() {
  case "$*" in
    *api.github.com/repos/muvxlc/herdr-intel-build/releases/latest*)
      printf '{"tag_name":"%s"}\n' "$FIXTURE_TAG" ;;
    *Herdr-macos-x86_64.zip.sha256*)
      if [[ ${FIXTURE_BAD_HASH:-0} == 1 ]]; then
        printf '%064d  Herdr-macos-x86_64.zip\n' 0
      else
        /bin/cat "$FIXTURE_DIR/Herdr-macos-x86_64.zip.sha256"
      fi ;;
    *Herdr-macos-x86_64.zip*)
      [[ ${FIXTURE_NO_ZIP:-0} != 1 ]] || return 1
      while [[ ${1:-} != -o && $# -gt 0 ]]; do shift; done
      cp "$FIXTURE_DIR/Herdr-macos-x86_64.zip" "$2" ;;
    *) printf 'Unexpected HTTP request: %s\n' "$*" >&2; return 1 ;;
  esac
}
export -f curl

# Real Herdr windows may be open while this fixture runs in a separate directory.
ps() { printf '%-16s\n' herdr; }
export -f ps

bash ./herdr-update --check
[[ ! -e "$HERDR_APPLICATIONS_DIR" ]]
if output=$(FIXTURE_BAD_HASH=1 bash ./herdr-update 2>&1); then
  printf 'Corrupt checksum was accepted\n' >&2
  exit 1
fi
[[ "$output" == *'SHA-256 mismatch.'* && ! -e "$HERDR_APPLICATIONS_DIR/Herdr.app" ]]
bash ./herdr-update
[[ "$("$HERDR_APPLICATIONS_DIR/Herdr.app/Contents/MacOS/Herdr" --version)" == "$version" ]]
[[ "$(bash ./herdr-update)" == *'already installed'* ]]

# An older bundle must survive a failed download and be replaced on success.
installed="$HERDR_APPLICATIONS_DIR/Herdr.app/Contents/MacOS/Herdr"
printf '#!/bin/bash\nprintf "herdr-app 0.0.0\\n"\n' > "$FIXTURE_DIR/old-herdr"
chmod +x "$FIXTURE_DIR/old-herdr"
mv "$FIXTURE_DIR/old-herdr" "$installed"
ps() { printf '%-16s\n' Herdr herdr; }
[[ "$(FIXTURE_NO_ZIP=1 bash ./herdr-update --auto)" == *'Update deferred.'* ]]
[[ "$("$installed" --version)" == 'herdr-app 0.0.0' ]]
ps() { printf '%-16s\n' herdr; }
if FIXTURE_BAD_HASH=1 bash ./herdr-update; then
  printf 'Corrupt update was accepted for an existing app\n' >&2
  exit 1
fi
[[ "$("$installed" --version)" == 'herdr-app 0.0.0' ]]
bash ./herdr-update --auto
[[ "$("$installed" --version)" == "$version" ]]
printf 'Updater smoke test passed.\n'
