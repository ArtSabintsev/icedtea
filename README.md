# IcedTea

IcedTea is a warm dark theme built primarily for [Ghostty](https://ghostty.org)
and [Rex](https://www.superlogical.com/rex), with matching presets for iTerm2,
VS Code / Cursor, Grok Build, and T3 Code so your terminal and editors stay
visually consistent.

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
- **T3 Code** — `t3/icedtea.json` (+ `scripts/install-t3.sh` to publish and set it as the environment theme, and `t3/terminal-palette.sh` for the 16 ANSI terminal colors)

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

### T3 Code

Publish `t3/icedtea.json` and set it as the environment theme via the installer:

```sh
git clone https://github.com/ArtSabintsev/icedtea.git ~/Developer/icedtea
~/Developer/icedtea/scripts/install-t3.sh
```

Or publish it directly with the `t3` CLI:

```sh
t3 theme set ~/Developer/icedtea/t3/icedtea.json --id icedtea
```

T3 Code picks up the theme live in both the desktop and web apps.

T3 Code's embedded terminal (`libghostty-vt`) hardcodes its default 16 ANSI colors instead of reading them from theme JSON. To align ANSI colors with IcedTea too, source `t3/terminal-palette.sh` from `~/.zshrc` or `~/.bashrc` (it only emits OSC 4 sequences when `TERM_PROGRAM=t3code`):

```sh
[[ -r "$HOME/Developer/icedtea/t3/terminal-palette.sh" ]] && source "$HOME/Developer/icedtea/t3/terminal-palette.sh"
```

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
