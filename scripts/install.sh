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

# Downloads a file and goes on where it stopped when the connection breaks.
fetch() {
    show="--silent --show-error"
    if [ "$3" = large ] && [ -t 2 ]; then show="--progress-bar"; fi
    try=1
    while :; do
        status=0
        curl --fail --location $show --connect-timeout 20 --speed-limit 100 --speed-time 30 --continue-at - --output "$2" "$1" || status=$?
        if [ "$status" = 0 ]; then return 0; fi
        if [ "$status" = 22 ] || [ "$try" = 5 ]; then return 1; fi
        # The server cannot go on in the middle of a file: from the start, then.
        if [ "$status" = 33 ]; then rm -f "$2"; fi
        echo "The connection broke; trying again..." >&2
        try=$((try + 1))
        sleep 2
    done
}

fetch "$base/SHA256SUMS" "$work/SHA256SUMS" small
expected="$(grep ' zi-linux-x64$' "$work/SHA256SUMS" | cut -d' ' -f1)"

if [ -n "$expected" ] && [ -f "$dir/zi" ] && [ "$(sha256sum "$dir/zi" | cut -d' ' -f1)" = "$expected" ]; then
    echo "$("$dir/zi" --version) is installed already, in $dir/zi"
else
    echo "Downloading zi (about 12 MB) from $base"
    fetch "$base/zi-linux-x64" "$work/zi-linux-x64" large
    if [ -z "$expected" ] || [ "$expected" != "$(sha256sum "$work/zi-linux-x64" | cut -d' ' -f1)" ]; then
        echo "zi: the download does not match SHA256SUMS; nothing was installed." >&2
        exit 1
    fi
    mkdir -p "$dir"
    chmod 755 "$work/zi-linux-x64"
    # A program that runs cannot be written over, but its name can be given to another file.
    cp -p "$work/zi-linux-x64" "$dir/.zi-new"
    mv -f "$dir/.zi-new" "$dir/zi"
    echo "Installed $("$dir/zi" --version) to $dir/zi"
fi

case ":$PATH:" in
    *":$dir:"*) ;;
    *) echo "Add $dir to your PATH, for example:  echo 'export PATH=\"$dir:\$PATH\"' >> ~/.profile" ;;
esac