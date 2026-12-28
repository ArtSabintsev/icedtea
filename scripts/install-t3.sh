#!/usr/bin/env bash
set -euo pipefail

# Publish IcedTea into T3 Code and set it as the environment theme.
#
# T3 Code refuses symlinks in its themes directory (reads with O_NOFOLLOW), so
# this publishes a regular file via `t3 theme set` (or updates the themes
# directory and settings.json atomically if the CLI is not installed yet).
# Idempotent: exits quietly when the published file and settings already match.

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
THEME_JSON="$ROOT/t3/icedtea.json"
THEME_ID="icedtea"
T3_HOME="${T3CODE_HOME:-$HOME/.t3}"
USERDATA_DIR="$T3_HOME/userdata"
THEMES_DIR="$USERDATA_DIR/themes"
DEST_THEME="$THEMES_DIR/${THEME_ID}.json"
SETTINGS="$USERDATA_DIR/settings.json"

if [[ ! -f "$THEME_JSON" ]]; then
  echo "install-t3: missing $THEME_JSON" >&2
  exit 1
fi

theme_is_current() {
  [[ -f "$DEST_THEME" && ! -L "$DEST_THEME" ]] || return 1
  cmp -s "$THEME_JSON" "$DEST_THEME" || return 1
  [[ -f "$SETTINGS" ]] || return 1
  if command -v python3 >/dev/null 2>&1; then
    python3 - "$SETTINGS" "$THEME_ID" <<'PY'
import json
import sys

settings_path, theme_id = sys.argv[1:]
try:
    with open(settings_path, encoding="utf-8") as f:
        data = json.load(f)
except Exception:
    sys.exit(1)
sys.exit(0 if isinstance(data, dict) and data.get("defaultTheme") == theme_id else 1)
PY
    return $?
  fi
  return 1
}

if theme_is_current; then
  exit 0
fi

# Prefer the t3 CLI so T3 Code handles validation, locking, and live reload.
find_t3_cli() {
  if command -v t3 >/dev/null 2>&1; then
    command -v t3
    return 0
  fi
  local candidate
  for candidate in "$HOME/.local/bin/t3" "$HOME/.t3/bin/t3"; do
    if [[ -x "$candidate" ]]; then
      printf '%s\n' "$candidate"
      return 0
    fi
  done
  return 1
}

run_t3_theme_set() {
  local cli app_dir app_bin entry
  if cli="$(find_t3_cli)"; then
    T3CODE_HOME="$T3_HOME" "$cli" theme set "$THEME_JSON" --id "$THEME_ID"
    return $?
  fi
  for app_dir in "/Applications/T3 Code.app" "/Applications/T3 Code (Beta).app"; do
    app_bin="$app_dir/Contents/MacOS/$(basename "$app_dir" .app)"
    entry="$app_dir/Contents/Resources/app.asar/apps/server/dist/bin.mjs"
    if [[ -x "$app_bin" && -f "$app_dir/Contents/Resources/app.asar" ]]; then
      ELECTRON_RUN_AS_NODE=1 T3CODE_HOME="$T3_HOME" \
        "$app_bin" "$entry" theme set "$THEME_JSON" --id "$THEME_ID"
      return $?
    fi
  done
  return 127
}

rc=0
run_t3_theme_set || rc=$?
if (( rc == 0 )); then
  exit 0
fi
if (( rc != 127 )); then
  exit "$rc"
fi

# Fallback when neither the CLI nor the desktop bundle is present yet.
if ! command -v python3 >/dev/null 2>&1; then
  echo "install-t3: neither t3 CLI nor python3 available" >&2
  exit 1
fi

mkdir -p "$THEMES_DIR"
tmp_theme="$THEMES_DIR/.${THEME_ID}.json.tmp.$$"
cp "$THEME_JSON" "$tmp_theme"
chmod 644 "$tmp_theme"
mv -f "$tmp_theme" "$DEST_THEME"

python3 - "$SETTINGS" "$THEME_ID" <<'PY'
import datetime
import json
import os
import sys

settings_path, theme_id = sys.argv[1:]
now = datetime.datetime.now(datetime.timezone.utc).strftime("%Y-%m-%dT%H:%M:%S.%f")[:-3] + "Z"

if os.path.isfile(settings_path):
    try:
        with open(settings_path, encoding="utf-8") as f:
            settings = json.load(f)
    except Exception:
        print(f"install-t3: skipped unreadable {settings_path}", file=sys.stderr)
        sys.exit(1)
    if not isinstance(settings, dict):
        print(f"install-t3: {settings_path} is not a JSON object", file=sys.stderr)
        sys.exit(1)
else:
    settings = {}

settings["defaultTheme"] = theme_id
settings["defaultThemeSetAt"] = now

tmp = settings_path + f".tmp.{os.getpid()}"
with open(tmp, "w", encoding="utf-8") as f:
    json.dump(settings, f, indent=2)
    f.write("\n")
os.chmod(tmp, 0o600)
os.replace(tmp, settings_path)
print(f'install-t3: published {theme_id} and set defaultTheme in {settings_path}')
PY
