#!/usr/bin/env bash
# lib/report.sh - Markdown reports, one file per finished exam, written to
# $CKAD_REPORTS_DIR (the repo's reports/ folder on the host, see compose.yaml).
# Reports are in Italian, like the README.

# report_markdown <report-json> - render one line of exams.jsonl as Markdown.
report_markdown() {
  local r="$1" labels
  labels=$(for d in $(domain_ids); do jq -cn --arg k "$d" --arg v "$(domain_label "$d")" '{($k): $v}'; done | jq -cs add)
  jq -r --argjson labels "$labels" \
    --arg when "$(date -d "@$(jq -r .finished_at <<<"$r")" '+%d/%m/%Y %H:%M')" \
    --arg used "$(fmt_clock "$(jq -r .used_seconds <<<"$r")")" \
    --arg duration "$(fmt_clock "$(jq -r .duration_seconds <<<"$r")")" '
    def esc: tostring | gsub("[\\r\\n]+"; " ") | gsub("(?<c>[\\\\|*_<>\\[\\]`])"; "\\" + .c);
    def code: "`" + (tostring | gsub("[\\r\\n]+"; " ") | gsub("`"; "\u0027")) + "`";
    ([.tasks[] | select(.pct < 100)] | sort_by(-(.weight * (100 - .pct)))) as $todo
    | "# Simulazione CKAD del \($when)", "",
      "**\(.score)%: \(if .passed then "superato" else "non superato" end)** (soglia \(.threshold)%)", "",
      "- Tempo usato: \($used) su \($duration)",
      "- Task completi: \([.tasks[] | select(.pct >= 100)] | length) su \(.tasks | length)", "",
      "## Punteggio per dominio", "",
      "| Dominio | Punteggio |", "|---|---:|",
      (.domains[] | "| \($labels[.domain] // .domain) | \(.score)% |"), "",
      "## Punteggio per task", "",
      "| # | Task | Scenario | Dominio | Peso | Punteggio | Segnato |", "|---:|---|---|---|---:|---:|:---:|",
      (.tasks[] | "| \(.index) | \(.title | esc) | \(.id | code) | \(.domain) | \(.weight)% | \(.pct | floor)% | \(if .flagged then "⚑" else "" end) |"),
      (if ($todo | length) > 0 then
        "", "## Da ripassare", "",
        "In ordine di peso perso: i primi sono quelli che valgono di più.",
        ($todo[]
          | "", "### \(.index). \(.title | esc) (\(.pct | floor)%)", "",
            (.missed[] | "- \(.name | esc) (\(.points) pt)" + (if (.reason // "") != "" then ": \(.reason | code)" else "" end)),
            "", "Per rifarlo: `ckad start \(.id)`, poi `ckad solution`.")
      else empty end)' <<<"$r"
}

# report_save <report-json> - write the report and print its path.
report_save() {
  local r="$1" file tmp
  mkdir -p "$CKAD_REPORTS_DIR" 2>/dev/null || return 1
  file="$CKAD_REPORTS_DIR/ckad-$(date -d "@$(jq -r .finished_at <<<"$r")" '+%Y-%m-%d_%H-%M').md"
  tmp=$(mktemp "$CKAD_REPORTS_DIR/.report.XXXXXX" 2>/dev/null) || return 1
  if report_markdown "$r" > "$tmp" && chmod 644 "$tmp" && mv -f "$tmp" "$file"; then
    # The container runs as root: give the file to whoever owns the folder.
    chown --reference="$CKAD_REPORTS_DIR" "$file" 2>/dev/null
    printf '%s\n' "$file"
  else
    rm -f "$tmp"
    return 1
  fi
}

# report_save_and_tell <report-json> - save, then say where. Never fatal: the
# result is already in exams.jsonl.
report_save_and_tell() {
  local file
  if file=$(report_save "$1"); then ok "Report saved: ${CKAD_REPORTS_LABEL:-$CKAD_REPORTS_DIR}/${file##*/}"
  else warn "Could not write the report to $CKAD_REPORTS_DIR. Retry with: ckad exam report --save"; return 1; fi
}
