# Apply IcedTea's 16-color ANSI palette to T3 Code's embedded terminal.
#
# T3 Code themes control terminal background, foreground, cursor, and selection,
# but its embedded libghostty-vt terminal hardcodes the 16 ANSI palette slots.
# libghostty-vt honors OSC 4 at runtime, so sourcing this file from ~/.zshrc or
# ~/.bashrc aligns ANSI colors with ghostty/IcedTea whenever TERM_PROGRAM=t3code.

_icedtea_t3_init_palette() {
  [ "${TERM_PROGRAM:-}" = "t3code" ] || return 0
  [ -t 1 ] || return 0
  [ -z "${TMUX:-}" ] || return 0
  case "${TERM:-dumb}" in
    dumb|screen*|tmux*) return 0 ;;
  esac

  _it_src=""
  if [ -n "${ZSH_VERSION:-}" ]; then
    # shellcheck disable=SC2296
    eval '_it_src="${(%):-%x}"'
  elif [ -n "${BASH_SOURCE:-}" ]; then
    _it_src="${BASH_SOURCE[0]}"
  fi

  _it_ghostty=""
  if [ -n "$_it_src" ]; then
    _it_dir="${_it_src%/*}"
    if [ "$_it_dir" = "$_it_src" ]; then
      _it_dir="."
    fi
    _it_ghostty="${_it_dir}/../ghostty/IcedTea"
  fi

  _it_esc="$(printf '\033')"
  _it_seq=""
  if [ -n "$_it_ghostty" ] && [ -r "$_it_ghostty" ]; then
    while IFS= read -r _it_line || [ -n "$_it_line" ]; do
      case "$_it_line" in
        "palette = "*=#[0-9A-Fa-f][0-9A-Fa-f][0-9A-Fa-f][0-9A-Fa-f][0-9A-Fa-f][0-9A-Fa-f])
          _it_pair="${_it_line#palette = }"
          _it_idx="${_it_pair%%=*}"
          _it_hex="${_it_pair#*#}"
          _it_r="${_it_hex%????}"
          _it_gb="${_it_hex#??}"
          _it_g="${_it_gb%??}"
          _it_b="${_it_gb#??}"
          _it_seq="${_it_seq}${_it_esc}]4;${_it_idx};rgb:${_it_r}/${_it_g}/${_it_b}${_it_esc}\\"
          ;;
      esac
    done <"$_it_ghostty"
  fi

  if [ -z "$_it_seq" ]; then
    _it_seq=$(printf \
      '\033]4;0;rgb:30/37/40\033\\\033]4;1;rgb:E6/6F/6F\033\\\033]4;2;rgb:86/D3/8B\033\\\033]4;3;rgb:D7/B8/66\033\\\033]4;4;rgb:82/B7/E8\033\\\033]4;5;rgb:C9/97/E8\033\\\033]4;6;rgb:78/D0/C8\033\\\033]4;7;rgb:D7/DE/E3\033\\\033]4;8;rgb:78/82/8B\033\\\033]4;9;rgb:F0/8C/8C\033\\\033]4;10;rgb:A4/E3/A7\033\\\033]4;11;rgb:E6/CB/7A\033\\\033]4;12;rgb:9C/CB/FF\033\\\033]4;13;rgb:DD/B5/F7\033\\\033]4;14;rgb:93/E1/DA\033\\\033]4;15;rgb:F3/F0/E8\033\\')
  fi

  _ICEDTEA_T3_OSC4="$_it_seq"
  unset _it_src _it_dir _it_ghostty _it_esc _it_seq _it_line _it_pair _it_idx _it_hex _it_r _it_gb _it_g _it_b

  printf '%s' "$_ICEDTEA_T3_OSC4"

  # Re-apply before each prompt in zsh in case T3 Code refreshes its default
  # palette after a theme/appearance toggle.
  if [ -n "${ZSH_VERSION:-}" ]; then
    _icedtea_t3_precmd() {
      [ -t 1 ] && [ -n "${_ICEDTEA_T3_OSC4:-}" ] && printf '%s' "$_ICEDTEA_T3_OSC4"
    }
    autoload -Uz add-zsh-hook
    add-zsh-hook -d precmd _icedtea_t3_precmd 2>/dev/null || true
    add-zsh-hook precmd _icedtea_t3_precmd
  fi
}

_icedtea_t3_init_palette
unset -f _icedtea_t3_init_palette
