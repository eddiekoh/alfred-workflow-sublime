# Sublime Text for Alfred

Version 1.0.3

| Keyword | What it does |
|---|---|
| `subc` | Opens the clipboard text in Sublime Text |
| `subo` | Opens the selection from the front Finder or Bloom window. With nothing selected, opens the current folder |

Both commands also have a hotkey trigger, left unassigned.

## Configuration

- **Open from Finder / Open from Bloom**: tick to use that app. When unticked, `subo` does nothing while that app is in front.
- Keywords and the Sublime Text app name.

The first run from Finder or Bloom makes macOS ask to let Alfred control that app. Allow it.

Clipboard text is saved to a file in the workflow cache so Sublime can open it. Copies older than a day are removed on the next `subc`.

The workflow icon is copied from your installed Sublime Text the first time you run `subo` or `subc`.

## Development

`./dev.sh` builds `dist/Sublime-Text.alfredworkflow` and opens it.
`./dev.sh --sync` copies the files into the installed workflow.
`./dev.sh --build` only builds the package.
