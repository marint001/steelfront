#!/bin/bash
# Steel Front on a Mac (Apple chip or Intel). Needs nothing but the tools macOS has. Usage, from the project folder:
#   bash tools/mac.sh run           play straight from the source
#   bash tools/mac.sh build         make dist/Steel Front.app and a zip of it
#   bash tools/mac.sh test core ... self-tests, one after the other (parts: see CLAUDE.md)
# The first call downloads Godot 4.8 from its official GitHub page (about 65 MB) into tools/.godot; the first build also
# downloads the export templates (1.35 GB) and keeps only the Mac part of them. Both are checked against Godot's checksums.
set -euo pipefail
cd "$(dirname "$0")/.."
BIN=tools/.godot; URL=https://github.com/godotengine/godot/releases/download/4.8-stable; mkdir -p "$BIN" dist
if [ "$(sysctl -n hw.optional.arm64 2>/dev/null || echo 0)" = 1 ]; then ARCH=arm64; PRESET=macOS; else ARCH=x86_64; PRESET="macOS Intel"; fi
GODOT="${GODOT:-$BIN/Godot.app/Contents/MacOS/Godot}"

fetch() { # file name on the release page: download it to tools/.godot and check it
  echo "Downloading $1 ..."; curl -fL --retry 3 -C - -o "$BIN/$1" "$URL/$1"; local want have
  want=$(curl -fsSL "$URL/SHA512-SUMS.txt" | awk -v f="$1" '$2 == f { print $1 }'); have=$(shasum -a 512 "$BIN/$1" | awk '{ print $1 }')
  if [ -z "$want" ] || [ "$want" != "$have" ]; then rm -f "$BIN/$1"; echo "The checksum of $1 is wrong. Deleted it, please try again."; exit 1; fi
}
if [ ! -x "$GODOT" ]; then Z="Godot_v4.8-stable_macos.$ARCH.zip"; fetch "$Z"; unzip -qo "$BIN/$Z" -d "$BIN"; rm -f "$BIN/$Z"; fi
if [ ! -d godot/.godot/imported ]; then echo "Preparing the project ..."; "$GODOT" --headless --path godot --import; fi

case "${1:-}" in
  run) exec "$GODOT" --path godot ;;
  build)
    if [ ! -f "$BIN/macos.zip" ]; then Z=Godot_v4.8-stable_export_templates.tpz; fetch "$Z"; unzip -qjo "$BIN/$Z" templates/macos.zip -d "$BIN"; rm -f "$BIN/$Z"; fi
    V=$(sed -n 's/^config\/version="\(.*\)"/\1/p' godot/project.godot); APP="dist/Steel Front.app"; ZIP="dist/SteelFront-Godot-$V-mac-$ARCH.zip"
    "$GODOT" --headless --path godot --import; rm -f "$ZIP"; "$GODOT" --headless --path godot --export-release "$PRESET" "$PWD/$ZIP"
    if [ ! -f "$ZIP" ]; then echo "The export failed, see the messages above."; exit 1; fi
    rm -rf "$APP"; unzip -qo "$ZIP" -d dist; codesign --verify --deep "$APP" && echo "Signature is fine (only for this Mac, not from Apple)."
    echo "Done: $APP"; echo "Zip for another Mac with the same kind of chip: $ZIP" ;;
  test)
    shift; [ $# -gt 0 ] || set -- core; BAD=0
    for P in "$@"; do L="dist/test_$P.log"; R=0; perl -e 'alarm shift; exec @ARGV' 400 "$GODOT" --path godot --windowed -- "--test=$P" > "$L" 2>&1 || R=$?
      grep -q "^PASS" "$L" || { R=1; echo "No test ran. Is \"$P\" the right name?"; }
      grep -E "^FAIL|SCRIPT ERROR" "$L" || true; echo "$P: $([ $R = 0 ] && echo passed || echo "NOT passed, see $L")"; [ $R = 0 ] || BAD=1; done
    exit $BAD ;;
  *) sed -n '2,7p' "$0"; exit 1 ;;
esac
