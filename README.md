![Logo](/aux/Head_light.svg#gh-light-mode-only)
![Logo](/aux/Head_dark.svg#gh-dark-mode-only)

# obsidian-config

Shared Obsidian configuration, symlinked from each vault.

## Common to all vaults

- `appearance.json`, `hotkeys.json`
- `themes/`, `snippets/`
- `plugins/`

## Profiles

- `profiles/notes/app.json` — editor settings for the note vaults
  (attachments in `./assets`, new notes in the current folder).

## Per-vault

Each vault keeps its own state in `.obsidian/`: `graph.json`,
`bookmarks.json` and `workspace.json`.

## Git hooks

Hooks are local: enable them once with `git config core.hooksPath .githooks`.
