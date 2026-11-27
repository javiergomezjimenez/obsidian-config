#!/usr/bin/env bash
# Regenerates THIRD-PARTY.md from the plugin and theme manifests.
# A plugin missing from aux/third-party-licenses.json is listed as
# "see upstream" and reported as a warning, so nothing breaks if you
# add a plugin and forget to update the map.

set -euo pipefail
cd "$(dirname "$0")/.."

MAP="aux/third-party-licenses.json"
OUT="THIRD-PARTY.md"

{
  echo "# Third-party components"
  echo
  echo "Generated from the plugin and theme manifests in this repository."
  echo "None of the software listed here is covered by the MIT license in"
  echo "\`LICENSE\`; each component keeps its own license and copyright."
  echo
  echo "| Component | Author | License | Source |"
  echo "| --- | --- | --- | --- |"

  for manifest in plugins/*/manifest.json themes/*/manifest.json; do
    [ -f "$manifest" ] || continue

    id=$(jq -r '.id // .name // empty' "$manifest")
    [ -n "$id" ] || continue

    author=$(jq -r '.author // "unknown"' "$manifest")
    author_url=$(jq -r '.authorUrl // ""' "$manifest")

    license=$(jq -r --arg id "$id" '.[$id].license // "see upstream"' "$MAP")
    source=$(jq -r --arg id "$id" --arg fallback "$author_url" \
      '.[$id].source // $fallback // "unknown"' "$MAP")

    printf '| `%s` | %s | %s | %s |\n' "$id" "$author" "$license" "$source"
  done
} > "$OUT"

missing=""
for manifest in plugins/*/manifest.json themes/*/manifest.json; do
  [ -f "$manifest" ] || continue
  id=$(jq -r '.id // .name // empty' "$manifest")
  [ -n "$id" ] || continue
  if ! jq -e --arg id "$id" 'has($id)' "$MAP" >/dev/null; then
    missing="$missing $id"
  fi
done

if [ -n "$missing" ]; then
  echo "warning: add a license for:$missing (in $MAP)" >&2
fi
