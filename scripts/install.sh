#!/bin/sh
# Installs zi on Linux (x86-64): downloads the release, checks its SHA-256 and puts it in ~/.local/bin.
#
#   curl -fsSL https://raw.githubusercontent.com/ziro-language/Ziro/main/scripts/install.sh | sh
#
# Settings (environment variables):
#   ZI_VERSION      a release tag such as v0.1.0 (default: the latest release)
#   ZI_INSTALL_DIR  where to put zi (default: $HOME/.local/bin)
#   ZI_BASE_URL     where the release files are (default: the GitHub release)
set -eu

repo="ziro-language/Ziro"
dir="${ZI_INSTALL_DIR:-$HOME/.local/bin}"

if [ "$(uname -s)" != "Linux" ] || [ "$(uname -m)" != "x86_64" ]; then
    echo "zi: this installer is for Linux on x86-64. On Windows use scripts/install.ps1." >&2
    exit 1
fi

if [ -n "${ZI_BASE_URL:-}" ]; then
    base="$ZI_BASE_URL"
elif [ -n "${ZI_VERSION:-}" ]; then
    base="https://github.com/$repo/releases/download/$ZI_VERSION"
else
    base="https://github.com/$repo/releases/latest/download"
fi

work="$(mktemp -d)"
trap 'rm -rf "$work"' EXIT

echo "Downloading zi from $base"
curl -fsSL "$base/zi-linux-x64" -o "$work/zi-linux-x64"
curl -fsSL "$base/SHA256SUMS" -o "$work/SHA256SUMS"

expected="$(grep ' zi-linux-x64$' "$work/SHA256SUMS" | cut -d' ' -f1)"
actual="$(sha256sum "$work/zi-linux-x64" | cut -d' ' -f1)"
if [ -z "$expected" ] || [ "$expected" != "$actual" ]; then
    echo "zi: the download does not match SHA256SUMS; nothing was installed." >&2
    exit 1
fi

mkdir -p "$dir"
cp "$work/zi-linux-x64" "$dir/zi"
chmod 755 "$dir/zi"
echo "Installed $("$dir/zi" --version) to $dir/zi"

case ":$PATH:" in
    *":$dir:"*) ;;
    *) echo "Add $dir to your PATH, for example:  echo 'export PATH=\"$dir:\$PATH\"' >> ~/.profile" ;;
esac