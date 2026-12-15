<img src=".github/assets/Head.svg" alt="Logo" width="100">

# My configuration

Shared Obsidian configuration, symlinked from each vault.

## Common to all vaults

- `appearance.json`, `hotkeys.json`
- `themes/`, `snippets/`
- `plugins/`

## Snippets

- `main` — highlight corners, heading spacing and list spacing.
- `print` — typography for printing and PDF export.
- `editorial` — masthead, dateline, lede, section fronts, venue buttons and chips
  for a note with `cssclasses: editorial`.

## Profiles

- `profiles/notes/app.json` — editor settings for the note vaults
  (attachments in `./assets`, new notes in the current folder).

## Per-vault

Each vault keeps its own state in `.obsidian/`: `graph.json`,
`bookmarks.json` and `workspace.json`.

<br>

> Enable *local **hooks*** once with 
> ```
> git config core.hooksPath .githooks
> ```

## Licensing

`LICENSE` (MIT) covers only the configuration files, snippets, documentation
and artwork authored in this repository. The bundled plugins and themes are
third-party and keep their own licenses.

`THIRD-PARTY.md` is generated from `aux/third-party-licenses.json`; the full
license texts live in `licenses/`. The pre-commit hook keeps them in sync:

- a plugin installed but missing from the map is looked up in Obsidian's
  registry and its license is downloaded;
- a plugin that is no longer installed has its entry and license file removed.

Installing or uninstalling a plugin needs no extra step: stage the plugin
folder (or use `git add .`) and commit. The hook needs `jq` (install it with `brew install jq`) and `curl`
(bundled with macOS). Without network it leaves the component as
"see upstream" and retries on the next commit.
