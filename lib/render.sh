#!/usr/bin/env bash
# lib/render.sh - a small Markdown-to-terminal renderer for question files.
# Supports: #/## headings, **bold**, `code`, - / * / 1. lists, > quotes,
# ``` fenced blocks and --- rules. Text is wrapped to the given width BEFORE
# styling so ANSI escapes never break the wrapping.

# _style_inline <text> - bold and inline code.
_style_inline() {
  local s="$1"
  if [ -n "$C_BOLD" ]; then
    s=$(printf '%s' "$s" | sed -e "s/\*\*\([^*]*\)\*\*/${C_BOLD}\1${C_RESET}/g" \
                               -e "s/\`\([^\`]*\)\`/${C_CYAN}\1${C_RESET}/g")
  else
    s=$(printf '%s' "$s" | sed -e 's/\*\*\([^*]*\)\*\*/\1/g' -e 's/`\([^`]*\)`/\1/g')
  fi
  printf '%s' "$s"
}

# _wrap <width> <first-prefix> <next-prefix> <text>
_wrap() {
  local width="$1" first="$2" next="$3" text="$4" avail line n=0
  avail=$(( width - ${#first} ))
  [ "$avail" -lt 20 ] && avail=20
  while IFS= read -r line; do
    if [ "$n" -eq 0 ]; then printf '%s%s\n' "$first" "$(_style_inline "$line")"
    else printf '%s%s\n' "$next" "$(_style_inline "$line")"; fi
    n=$((n + 1))
  done < <(printf '%s\n' "$text" | fold -s -w "$avail" | sed 's/[[:space:]]*$//')
}

# render_markdown <file> [width]
render_markdown() {
  local file="$1" width="${2:-$(term_cols)}" line in_code=false indent bullet rest
  [ -f "$file" ] || { echo "(question file missing: $file)"; return 1; }
  [ "$width" -gt 100 ] && width=100

  while IFS= read -r line || [ -n "$line" ]; do
    if [[ "$line" =~ ^\`\`\` ]]; then
      if [ "$in_code" = true ]; then in_code=false; else in_code=true; fi
      continue
    fi
    if [ "$in_code" = true ]; then
      printf '  %s│%s %s%s%s\n' "$C_GREY" "$C_RESET" "$C_CYAN" "$line" "$C_RESET"
      continue
    fi
    if [[ "$line" =~ ^#[[:space:]]+(.*)$ ]]; then
      printf '%s%s%s\n' "$C_BOLD$C_MAGENTA" "${BASH_REMATCH[1]}" "$C_RESET"
      continue
    fi
    if [[ "$line" =~ ^#{2,}[[:space:]]+(.*)$ ]]; then
      printf '%s%s%s\n' "$C_BOLD$C_BLUE" "${BASH_REMATCH[1]}" "$C_RESET"
      continue
    fi
    if [[ "$line" =~ ^(---+|\*\*\*+)$ ]]; then
      hr "$(( width < 60 ? width : 60 ))"
      continue
    fi
    if [ -z "${line//[[:space:]]/}" ]; then
      echo
      continue
    fi
    if [[ "$line" =~ ^([[:space:]]*)[-*][[:space:]]+(.*)$ ]]; then
      indent="${BASH_REMATCH[1]}"; rest="${BASH_REMATCH[2]}"
      _wrap "$width" "${indent}  • " "${indent}    " "$rest"
      continue
    fi
    if [[ "$line" =~ ^([[:space:]]*)([0-9]+)\.[[:space:]]+(.*)$ ]]; then
      indent="${BASH_REMATCH[1]}"; bullet="${BASH_REMATCH[2]}."; rest="${BASH_REMATCH[3]}"
      _wrap "$width" "${indent}  ${bullet} " "${indent}  ${bullet//?/ } " "$rest"
      continue
    fi
    if [[ "$line" =~ ^\>[[:space:]]?(.*)$ ]]; then
      _wrap "$width" "  ${C_YELLOW}▌${C_RESET} " "  ${C_YELLOW}▌${C_RESET} " "${BASH_REMATCH[1]}"
      continue
    fi
    _wrap "$width" "" "" "$line"
  done < "$file"
}
