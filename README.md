![Logo](/aux/Head.svg)

# My own configuration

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

<br>
<br>

> [!NOTE] **Hooks** *local*
> Enable them once with `git config core.hooksPath .githooks`
