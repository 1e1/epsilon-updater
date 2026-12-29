#!/bin/bash
# Install NumWorks Updater on macOS without the Gatekeeper alert.
#
#   curl -fsSL https://raw.githubusercontent.com/1e1/epsilon-updater/main/scripts/install-macos.sh | bash
#   curl -fsSL …/install-macos.sh | bash -s -- --native     # native window instead of the browser page
#
# Why it works: the app is unsigned (no paid Apple account), and Gatekeeper only blocks files that
# carry the com.apple.quarantine attribute — which browsers set and curl does not. The script picks
# the right zip for this Mac, unpacks it into ~/Applications and opens it.
#
# Options: --native | --legacy   edition (default: browser page, the lowest system floor)
#          --version vX.Y.Z      a given release instead of the latest
#          --dest DIR            install directory (default: ~/Applications)
#          --no-open             install only
# bash 3.2 compatible (the /bin/bash shipped with macOS).
set -euo pipefail

REPO="1e1/epsilon-updater"
edition="browser"
version="latest"
dest="$HOME/Applications"
open_app=1

while [ $# -gt 0 ]; do
  case "$1" in
    --native) edition="native" ;;
    --legacy) edition="legacy" ;;
    --version) version="$2"; shift ;;
    --dest) dest="$2"; shift ;;
    --no-open) open_app=0 ;;
    -h|--help) echo "usage: install-macos.sh [--native|--legacy] [--version vX.Y.Z] [--dest DIR] [--no-open]"; exit 0 ;;
    *) echo "unknown option: $1" >&2; exit 2 ;;
  esac
  shift
done

die() { echo "error: $*" >&2; exit 1; }

[ "$(uname -s)" = "Darwin" ] || die "this installer is for macOS"

# Real hardware, even when this shell runs under Rosetta.
if [ "$(sysctl -n hw.optional.arm64 2>/dev/null || echo 0)" = "1" ]; then arch="arm64"; else arch="x86_64"; fi

os="$(sw_vers -productVersion)"
major="${os%%.*}"
minor="$(echo "$os" | cut -d. -f2)"
if [ "$major" -eq 10 ]; then
  [ "$minor" -ge 12 ] || die "macOS $os is below the 10.12 floor"
fi

# Floors measured on the shipped bytes: native 12.0, browser 10.13 (arm64: 11), legacy 10.12 x86_64.
if [ "$edition" = "native" ] && [ "$major" -lt 12 ]; then
  echo "macOS $os is below the native window's 12.0 floor: installing the browser edition." >&2
  edition="browser"
fi
if [ "$edition" = "browser" ] && [ "$arch" = "x86_64" ] && [ "$major" -eq 10 ] && [ "$minor" -lt 13 ]; then
  edition="legacy"
fi
if [ "$edition" = "legacy" ] && [ "$arch" = "arm64" ]; then
  edition="browser"   # no arm64 legacy build; every Apple Silicon Mac is above its floor anyway
fi

case "$edition" in
  native)  asset="NumWorks-Updater-native-macos-$arch.zip"; app="NumWorks Updater (natif).app" ;;
  legacy)  asset="NumWorks-Updater-legacy-macos-x86_64.zip"; app="NumWorks Updater.app" ;;
  browser) asset="NumWorks-Updater-macos-$arch.zip";        app="NumWorks Updater.app" ;;
esac

if [ "$version" = "latest" ]; then
  url="https://github.com/$REPO/releases/latest/download/$asset"
else
  url="https://github.com/$REPO/releases/download/$version/$asset"
fi

tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT

echo "macOS $os ($arch) -> $asset"
curl -fL --progress-bar "$url" -o "$tmp/app.zip" || die "download failed: $url"
ditto -x -k "$tmp/app.zip" "$tmp/x"
[ -d "$tmp/x/$app" ] || die "unexpected archive content (no '$app')"

mkdir -p "$dest"
rm -rf "${dest:?}/$app"
ditto "$tmp/x/$app" "$dest/$app"
# Belt and braces: nothing above sets the attribute, but a proxy or MDM tool might.
xattr -dr com.apple.quarantine "$dest/$app" 2>/dev/null || true

echo "installed: $dest/$app"
if [ "$open_app" -eq 1 ]; then
  open "$dest/$app"
fi
