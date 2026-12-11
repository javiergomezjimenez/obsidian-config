#!/usr/bin/env bash
# Regenerate THIRD-PARTY.md from the installed plugins and themes.
#
# Usage: ./aux/update-third-party.sh [--sync] [--verbose]
#
#   --sync     add missing license entries and prune stale ones first
#   --verbose  print what is added or pruned
#
# Silent on success. Warnings go to stderr and never abort a commit.

set -uo pipefail
cd "$(dirname "$0")/.."

MAP="aux/third-party-licenses.json"
OUT="THIRD-PARTY.md"
SYNC=0
VERBOSE=0
for arg in "$@"; do
  case "$arg" in
    --sync) SYNC=1 ;;
    --verbose) VERBOSE=1 ;;
  esac
done

say() { [ "$VERBOSE" = 1 ] && printf '%s\n' "$*" >&2; return 0; }

tmp=""
tmp_out=""
trap 'rm -f "$tmp" "$tmp_out"' EXIT

manifest_id() { jq -r '.id // .name // empty' "$1" 2>/dev/null; }

installed=""
for manifest in plugins/*/manifest.json themes/*/manifest.json; do
  [ -f "$manifest" ] || continue
  id=$(manifest_id "$manifest")
  [ -n "$id" ] && installed="$installed$id"$'\n'
done

if [ "$SYNC" = 1 ]; then
  for manifest in plugins/*/manifest.json themes/*/manifest.json; do
    [ -f "$manifest" ] || continue
    id=$(manifest_id "$manifest")
    [ -n "$id" ] || continue
    license=$(jq -r --arg id "$id" '.[$id].license // ""' "$MAP" 2>/dev/null)
    file=$(jq -r --arg id "$id" '.[$id].license_file // ""' "$MAP" 2>/dev/null)
    ready=no
    if [ -n "$license" ] && [ "$license" != "see upstream" ] && [ -n "$file" ] && [ -f "$file" ]; then
      ready=yes
    fi
    if [ "$ready" != "yes" ]; then
      if ./aux/add-plugin.sh "$id" >/dev/null 2>&1; then
        say "synced $id"
      fi
    fi
  done

  jq -r 'keys[]' "$MAP" 2>/dev/null | while IFS= read -r id; do
    if ! printf '%s' "$installed" | grep -qxF "$id"; then
      tmp=$(mktemp "$MAP.XXXXXX") && jq -S --arg id "$id" 'del(.[$id])' "$MAP" > "$tmp" && mv "$tmp" "$MAP"
      say "pruned entry $id"
    fi
  done

  find licenses -maxdepth 1 -type f 2>/dev/null | while IFS= read -r file; do
    if ! jq -e --arg f "$file" '[.[] | select(.license_file == $f)] | length > 0' "$MAP" >/dev/null 2>&1; then
      rm -f "$file"
      say "pruned $file"
    fi
  done
fi

tmp_out=$(mktemp "aux/third-party.md.XXXXXX")
{
  printf '# Third-party components\n\n'
  printf 'The MIT license in `LICENSE` covers only the configuration files,\n'
  printf 'snippets, documentation and artwork authored in this repository.\n'
  printf 'The components below are third-party and keep their own licenses.\n\n'
  printf '| Component | Author | License | Copyright | License file | Source |\n'
  printf '| --- | --- | --- | --- | --- | --- |\n'

  for manifest in plugins/*/manifest.json themes/*/manifest.json; do
    [ -f "$manifest" ] || continue
    id=$(manifest_id "$manifest")
    [ -n "$id" ] || continue
    author=$(jq -r '.author // "unknown"' "$manifest")
    author_url=$(jq -r '.authorUrl // ""' "$manifest")
    license=$(jq -r --arg id "$id" '.[$id].license // "see upstream"' "$MAP")
    copyright=$(jq -r --arg id "$id" '.[$id].copyright // "unknown"' "$MAP")
    file=$(jq -r --arg id "$id" '.[$id].license_file // ""' "$MAP")
    source=$(jq -r --arg id "$id" --arg fallback "$author_url" '.[$id].source // $fallback // "unknown"' "$MAP")
    if [ -n "$file" ]; then
      filecell="[\`$file\`]($file)"
    else
      filecell="—"
    fi
    printf '| `%s` | %s | %s | %s | %s | %s |\n' "$id" "$author" "$license" "$copyright" "$filecell" "$source"
  done
} > "$tmp_out"
chmod 644 "$tmp_out"
mv "$tmp_out" "$OUT"

for manifest in plugins/*/manifest.json themes/*/manifest.json; do
  [ -f "$manifest" ] || continue
  id=$(manifest_id "$manifest")
  [ -n "$id" ] || continue
  file=$(jq -r --arg id "$id" '.[$id].license_file // ""' "$MAP" 2>/dev/null)
  if [ -z "$file" ] || [ ! -f "$file" ]; then
    printf 'warning: %s has no license file yet\n' "$id" >&2
  fi
done

exit 0
