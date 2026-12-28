#!/usr/bin/env bash
# Point package.nix at the newest version in Anthropic's apt repo.
set -euo pipefail
nix=$(dirname "$(readlink -f "$0")")/../package.nix
index=https://downloads.claude.ai/claude-desktop/apt/stable/dists/stable/main/binary-amd64/Packages
read -r version sha < <(curl -fsS "$index" | awk '
  /^$/ { p = v = "" }
  $1 == "Package:" { p = $2 }
  $1 == "Version:" { v = $2 }
  $1 == "SHA256:" && p == "claude-desktop" { print v, $2 }
' | sort -V | tail -n 1)
[[ $version =~ ^[0-9.]+$ && $sha =~ ^[0-9a-f]{64}$ ]] || { echo "unexpected index contents" >&2; exit 1; }
sed -i -e "s/^  version = \".*\";/  version = \"$version\";/" \
       -e "s/^    sha256 = \".*\";/    sha256 = \"$sha\";/" "$nix"
echo "claude-desktop $version"
