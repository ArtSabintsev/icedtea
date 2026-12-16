#!/usr/bin/env bash
set -euo pipefail

# Link this checkout into Grok Build.
#
# The editor theme is the Cursor extension at ~/.cursor/extensions/arthur.icedtea.
# The Agent window reads ~/Library/Application Support/Cursor/molten/themes/IcedTea.json
# and only keeps that choice when an editor theme has the same label. One checkout
# supplies both. Dark mode is set to IcedTea. Light mode is left alone.
# The app applies the sync at launch.

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
THEME_JSON="$ROOT/themes/icedtea-color-theme.json"
EXT_DIR="$HOME/.cursor/extensions/arthur.icedtea"
OLD_EXT="$HOME/.cursor/extensions/arthur.icedtea-1.0.0"
MOLTEN_THEMES="$HOME/Library/Application Support/Cursor/molten/themes"
MOLTEN_LINK="$MOLTEN_THEMES/IcedTea.json"
SETTINGS="$HOME/Library/Application Support/Cursor/User/settings.json"
EXTENSIONS_JSON="$HOME/.cursor/extensions/extensions.json"

if [[ ! -f "$THEME_JSON" ]]; then
  echo "install-grok-build: missing $THEME_JSON" >&2
  exit 1
fi

if ! command -v python3 >/dev/null 2>&1; then
  echo "install-grok-build: python3 not available" >&2
  exit 1
fi

mkdir -p "$HOME/.cursor/extensions" "$MOLTEN_THEMES"

if [[ -L "$OLD_EXT" ]]; then
  case "$(readlink "$OLD_EXT")" in
    *grok-build/icedtea*)
      rm -f "$OLD_EXT"
      echo "install-grok-build: removed $OLD_EXT"
      ;;
  esac
fi

root_real="$(cd "$ROOT" && pwd -P)"
if [[ -L "$EXT_DIR" ]]; then
  ln -sfn "$ROOT" "$EXT_DIR"
elif [[ -d "$EXT_DIR" ]]; then
  ext_real="$(cd "$EXT_DIR" && pwd -P)"
  if [[ "$ext_real" != "$root_real" ]]; then
    echo "install-grok-build: $EXT_DIR is a different checkout; leaving it" >&2
  fi
else
  ln -s "$ROOT" "$EXT_DIR"
  echo "install-grok-build: linked $EXT_DIR"
fi

if [[ -L "$MOLTEN_LINK" ]]; then
  ln -sfn "$THEME_JSON" "$MOLTEN_LINK"
elif [[ -e "$MOLTEN_LINK" ]]; then
  echo "install-grok-build: $MOLTEN_LINK exists and is not a symlink; leaving it" >&2
else
  ln -s "$THEME_JSON" "$MOLTEN_LINK"
  echo "install-grok-build: linked $MOLTEN_LINK"
fi

python3 - "$SETTINGS" "$EXTENSIONS_JSON" "$EXT_DIR" "$ROOT/package.json" <<'PY'
import json
import os
import sys

settings_path, extensions_path, ext_dir, package_path = sys.argv[1:]
theme = "IcedTea"
wanted = {
    "workbench.colorTheme": theme,
    "workbench.preferredDarkColorTheme": theme,
}

with open(package_path, encoding="utf-8") as f:
    version = json.load(f).get("version") or "0.0.0"

def dump(path, data, indent):
    tmp = path + ".tmp"
    with open(tmp, "w", encoding="utf-8") as f:
        json.dump(data, f, indent=indent)
        f.write("\n")
    os.replace(tmp, path)

if os.path.isfile(settings_path):
    try:
        with open(settings_path, encoding="utf-8") as f:
            settings = json.load(f)
    except Exception:
        print(f"install-grok-build: skipped unreadable {settings_path}", file=sys.stderr)
        settings = None
    if isinstance(settings, dict):
        changed = [key for key, value in wanted.items() if settings.get(key) != value]
        if changed:
            settings.update(wanted)
            dump(settings_path, settings, 4)
            print("install-grok-build: set " + ", ".join(changed))
else:
    print(f"install-grok-build: {settings_path} missing; links are in place")

relative = os.path.basename(ext_dir)
entry = {
    "identifier": {"id": "arthur.icedtea"},
    "version": version,
    "location": {
        "$mid": 1,
        "fsPath": ext_dir,
        "external": "file://" + ext_dir,
        "path": ext_dir,
        "scheme": "file",
    },
    "relativeLocation": relative,
    "metadata": {
        "isApplicationScoped": True,
        "installedTimestamp": 0,
        "source": "local",
        "publisherDisplayName": "Arthur Sabintsev",
        "updated": False,
        "private": False,
        "isPreReleaseVersion": False,
        "hasPreReleaseVersion": False,
    },
}

if os.path.isfile(extensions_path):
    try:
        with open(extensions_path, encoding="utf-8") as f:
            installed = json.load(f)
    except Exception:
        print(f"install-grok-build: skipped unreadable {extensions_path}", file=sys.stderr)
        installed = None
else:
    installed = []

if isinstance(installed, list):
    kept = []
    replaced = False
    for item in installed:
        if not isinstance(item, dict):
            kept.append(item)
            continue
        ident = (item.get("identifier") or {}).get("id")
        loc = item.get("relativeLocation")
        if ident == "arthur.icedtea" or loc in {relative, "arthur.icedtea-1.0.0"}:
            if not replaced:
                kept.append(entry)
                replaced = True
            continue
        kept.append(item)
    if not replaced:
        kept.append(entry)
    if kept != installed:
        dump(extensions_path, kept, 2)
        print("install-grok-build: registered arthur.icedtea")
PY
