#!/usr/bin/env bash
# Add or refresh one third-party component: its license text in licenses/ and
# its entry in aux/third-party-licenses.json.
#
# Usage: ./aux/add-plugin.sh <id> [owner/repo]
#
# <id> is the folder name under plugins/ or the theme name (e.g. "Minimal").
# Without [owner/repo] the repository is looked up in Obsidian's registries.
# Prints nothing on success; prints a one-line error and exits 1 on failure.

set -euo pipefail
cd "$(dirname "$0")/.."

MAP="aux/third-party-licenses.json"
PLUGINS_URL="https://raw.githubusercontent.com/obsidianmd/obsidian-releases/master/community-plugins.json"
THEMES_URL="https://raw.githubusercontent.com/obsidianmd/obsidian-releases/master/community-css-themes.json"
CURL=(curl -fsSL --connect-timeout 5 --max-time 25)

die() { printf 'add-plugin: %s\n' "$*" >&2; exit 1; }

[ $# -ge 1 ] || die "usage: $0 <id> [owner/repo]"
id=$1
repo=${2:-}

if [ -f "plugins/$id/manifest.json" ]; then
  manifest="plugins/$id/manifest.json"
  kind=plugin
elif [ -f "themes/$id/manifest.json" ]; then
  manifest="themes/$id/manifest.json"
  kind=theme
else
  die "no manifest for '$id'"
fi

author=$(jq -r '.author // "unknown"' "$manifest")

if [ -z "$repo" ]; then
  if [ "$kind" = plugin ]; then
    repo=$("${CURL[@]}" "$PLUGINS_URL" 2>/dev/null \
      | jq -r --arg id "$id" '.[] | select(.id == $id) | .repo' 2>/dev/null \
      | head -n1 || true)
  else
    repo=$("${CURL[@]}" "$THEMES_URL" 2>/dev/null \
      | jq -r --arg name "$id" '.[] | select(.name == $name) | .repo' 2>/dev/null \
      | head -n1 || true)
  fi
fi
[ -n "$repo" ] && [ "$repo" != "null" ] || die "cannot resolve the repository for '$id'; pass owner/repo"

license_json=$("${CURL[@]}" -H "Accept: application/vnd.github+json" \
  "https://api.github.com/repos/$repo/license" 2>/dev/null) \
  || die "cannot fetch the license for $repo"

spdx=$(jq -r '.license.spdx_id // empty' <<<"$license_json")
[ -n "$spdx" ] && [ "$spdx" != "NOASSERTION" ] || die "no recognized license for $repo"

content=$(jq -r '.content // empty' <<<"$license_json" | tr -d '\n' | openssl base64 -d -A)
[ -n "$content" ] || die "empty license for $repo"

copyright=$(printf '%s\n' "$content" | grep -m1 -i 'copyright' | sed 's/^[[:space:]]*//' || true)
case "$spdx" in
  GPL-*|AGPL-*|LGPL-*) copyright="$author" ;;
esac
[ -n "$copyright" ] || copyright="$author"

safe_spdx=$(printf '%s' "$spdx" | tr ' /' '__')
license_file="licenses/${id}-${safe_spdx}.txt"
mkdir -p licenses
tmp=""
tmp_map=""
trap 'rm -f "$tmp" "$tmp_map"' EXIT
tmp=$(mktemp "licenses/.${id}.XXXXXX")
printf '%s\n' "$content" > "$tmp"
mv "$tmp" "$license_file"
chmod 644 "$license_file"

tmp_map=$(mktemp "$MAP.XXXXXX")
jq -S --arg id "$id" --arg license "$spdx" --arg copyright "$copyright" \
   --arg file "$license_file" --arg source "https://github.com/$repo" \
   '.[$id] = {
      license: $license,
      copyright: $copyright,
      license_file: $file,
      source: $source
    }' "$MAP" > "$tmp_map"
mv "$tmp_map" "$MAP"