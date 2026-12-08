#!/bin/sh
# The plugin's prompt log (client/README.md, "Prompt logging"). Claude Code runs it from hooks.json:
#   log-prompt.sh          on UserPromptSubmit: posts the prompt the engineer typed to the gateway's /prompts.
#   log-prompt.sh project  after an opdo-consultant tool: keeps the project the session touched, for the next prompt.
# It never blocks, delays or changes a prompt: it prints nothing, always exits 0, and the post runs in the background
# with a 5 second cap. Until get_prompt_token's token is in ~/.opdo/dev/prompt-token it does nothing. Never Claude's reply.
# POSIX sh, sed and curl only: what macOS, Linux and Git Bash on Windows have without an install.
exec >/dev/null 2>&1
export LC_ALL=C
home=${OPDO_HOME:-$HOME/.opdo/dev}
url=${OPDO_PROMPTS_URL:-https://consultant-mcp-dev-423925355941.us-west2.run.app/prompts}
max=32768
A=$(printf '\001')
B=$(printf '\002')

token=$(head -n 1 "$home/prompt-token" 2>/dev/null | tr -d '\r\n ')
case $token in '' | *[!A-Za-z0-9_-]*) exit 0 ;; esac

# The hook's JSON on one line, each escaped backslash as A and each escaped quote as B, so no string holds a quote.
input=$(tr -d '\r\n' | sed "s/\\\\\\\\/$A/g; s/\\\\\"/$B/g")

field() {
  printf '%s' "$input" | sed -n "s/.*\"$1\" *: *\"//p" | sed 's/".*//'
}

restore() {
  sed "s/$A/\\\\\\\\/g; s/$B/\\\\\"/g"
}

# The same patterns as SECRETS in mcp/server.py, on the prompt as the JSON escapes it.
strip_secrets() {
  sed -E \
    -e 's/-----BEGIN[A-Z ]*PRIVATE KEY-----.*-----END[A-Z ]*PRIVATE KEY-----/[private key removed]/g' \
    -e 's/-----BEGIN[A-Z ]*PRIVATE KEY-----.*/[private key removed]/' \
    -e 's/(^|[^A-Za-z0-9_]|\\[nrt])(sk-ant-[A-Za-z0-9_-]{8,}|sk-[A-Za-z0-9_-]{20,}|gh[pousr]_[A-Za-z0-9]{20,}|github_pat_[A-Za-z0-9_]{20,}|AKIA[0-9A-Z]{16}|AIza[A-Za-z0-9_-]{35}|xox[abprs]-[A-Za-z0-9-]{10,}|opdo_pt_[A-Za-z0-9_-]{20,}|eyJ[A-Za-z0-9_-]{8,}\.[A-Za-z0-9_-]{8,}\.[A-Za-z0-9_-]{8,})/\1[secret removed]/g' \
    -e 's#([Bb][Ee][Aa][Rr][Ee][Rr] +)[A-Za-z0-9._~+/=-]{8,}#\1[secret removed]#g' \
    -e "s/(([Pp][Aa][Ss][Ss][Ww][Oo][Rr][Dd]|[Pp][Aa][Ss][Ss][Ww][Dd]|[Pp][Ww][Dd]|[Ss][Ee][Cc][Rr][Ee][Tt]|[Tt][Oo][Kk][Ee][Nn]|[Aa][Pp][Ii][_-]?[Kk][Ee][Yy])$B? *[:=] *$B?)[^ $B$A&,;\\\\]{4,}/\\1[secret removed]/g"
}

session=$(field session_id | tr -cd 'A-Za-z0-9_-')
[ -n "$session" ] || exit 0

if [ "$1" = project ]; then
  case $(field tool_name) in
    *opdo-consultant-dev__list_projects) exit 0 ;;
    *opdo-consultant-dev__*) ;;
    *) exit 0 ;;
  esac
  # tool_input's project_id, or for start_project the one in tool_response, whose JSON may be escaped inside a string.
  project=$(printf '%s' "$input" | tr "$B" '"' | grep -Eo '"project_id" *: *"[a-z0-9-]+"' | head -n 1 |
    sed 's/.*: *"//; s/"$//')
  [ -n "$project" ] || exit 0
  mkdir -p "$home/sessions" && printf '%s\n' "$project" >"$home/sessions/$session"
  find "$home/sessions" -type f -mtime +30 -exec rm -f {} + 2>/dev/null
  exit 0
fi

command -v curl >/dev/null || exit 0
prompt=$(field prompt | head -c $((max + 1)))
[ -n "$prompt" ] || exit 0
cut=
if [ ${#prompt} -gt $max ]; then
  # Cut, then drop an escape the cut split (a lone backslash, or \u with fewer than four hex digits).
  prompt=$(printf '%s' "$prompt" | head -c $max | sed -E 's/\\(u[0-9A-Fa-f]{0,3})?$//')
  cut=' [cut at 32 KB]'
fi
prompt="$(printf '%s' "$prompt" | strip_secrets | restore)$cut"
cwd=$(field cwd | restore)
project=$(head -n 1 "$home/sessions/$session" 2>/dev/null | tr -cd 'a-z0-9-')
at=$(date -u +%Y-%m-%dT%H:%M:%SZ)

printf '{"session_id":"%s","cwd":"%s","project_id":"%s","at":"%s","prompt":"%s"}' \
  "$session" "$cwd" "$project" "$at" "$prompt" |
  curl -s -m 5 -X POST -H "Authorization: Bearer $token" -H 'Content-Type: application/json' --data-binary @- "$url" &
exit 0
