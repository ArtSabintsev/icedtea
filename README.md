# IcedTea

IcedTea is a warm dark theme built primarily for [Ghostty](https://ghostty.org)
and [Rex](https://www.superlogical.com/rex), with matching presets for iTerm2,
VS Code / Cursor, and Grok Build so your terminal and editor stay visually consistent.

It's derived from Arthur's [Cognac](https://github.com/ArtSabintsev/Cognac)
palette — a soft charcoal background with muted, alluring tones — but retuned
for long CLI sessions: larger readable text, visible dim output, calmer
warning/error colors, and separable ANSI colors for `git`, test output, logs,
and prompts.

![IcedTea terminal preview](assets/preview.png)

## What's included

- **Ghostty** — `ghostty/IcedTea` (primary target)
- **Rex** — imports `ghostty/IcedTea` natively
- **iTerm2** — `iterm/IcedTea.itermcolors`
- **VS Code / Cursor** — `themes/icedtea-color-theme.json` (+ `package.json` extension manifest)
- **Grok Build** — the same color theme. `scripts/install-grok-build.sh` also links it into the Agent window.

## Install

### Ghostty

Copy the theme into Ghostty's custom theme directory:

```sh
mkdir -p ~/.config/ghostty/themes
cp ghostty/IcedTea ~/.config/ghostty/themes/IcedTea
```

Then add this to `~/.config/ghostty/config`:

```text
theme = IcedTea
```

Reload Ghostty's configuration after changing the theme.

### Rex

Import `ghostty/IcedTea` from:

```text
Rex Settings -> Themes -> Import
```

Or import and select it from the CLI (requires **Settings -> General -> Remote Control**):

```sh
rex -C <client> do client.theme.import path=/absolute/path/to/icedtea/ghostty/IcedTea
```

### iTerm2

Import `iterm/IcedTea.itermcolors` from:

```text
iTerm2 Settings -> Profiles -> Colors -> Color Presets -> Import
```

### VS Code or Cursor

Clone this repo into your local extensions directory and reload the editor.

```sh
git clone https://github.com/ArtSabintsev/icedtea.git ~/.vscode/extensions/arthur.icedtea
```

For Cursor:

```sh
git clone https://github.com/ArtSabintsev/icedtea.git ~/.cursor/extensions/arthur.icedtea
```

Then select `IcedTea` from the color theme picker.

### Grok Build

Grok Build reads Cursor's extension directory, and its Agent window reads a second copy of the theme from Cursor's user-theme folder. Clone this repo, then run the installer:

```sh
git clone https://github.com/ArtSabintsev/icedtea.git ~/Developer/icedtea
~/Developer/icedtea/scripts/install-grok-build.sh
```

Restart Grok Build. The script selects IcedTea for dark mode and leaves light mode alone. If this checkout already lives at `~/.cursor/extensions/arthur.icedtea`, run the script from there.

## Core Palette

| Role | Hex |
| --- | --- |
| Background | `#20242A` |
| Foreground | `#ECE6DA` |
| Bold | `#FFF2C2` |
| Cursor | `#F0C76A` |
| Selection | `#345A70` |
| Red | `#E66F6F` |
| Green | `#86D38B` |
| Yellow | `#D7B866` |
| Blue | `#82B7E8` |
| Magenta | `#C997E8` |
| Cyan | `#78D0C8` |
| Dim | `#78828B` |
