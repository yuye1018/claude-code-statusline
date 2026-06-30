#!/bin/bash
input=$(cat)
SEP=$(printf '\xc2\xb7')
FIL=$(printf '\xe2\x96\x88')
EMP=$(printf '\xe2\x96\x91')
UP=$(printf '\xe2\x86\x91')
DN=$(printf '\xe2\x86\x93')

c() { printf '\033[%sm%s\033[0m' "$1" "$2"; }

fmt() {
  n=${1:-}
  case "$n" in ''|null) return 1 ;;
    *) if [ "$n" -ge 1000000 ] 2>/dev/null; then awk -v n="$n" 'BEGIN{printf "%.1fM", n/1000000}'
       elif [ "$n" -ge 1000 ] 2>/dev/null; then awk -v n="$n" 'BEGIN{printf "%.1fk", n/1000}'
       else printf '%s' "$n"
       fi ;;
  esac
}

JQ=$(command -v jq) || { printf 'statusline: jq not found in PATH\n' >&2; exit 1; }

model=$(printf '%s' "$input" | $JQ -r '.model.display_name // .model.id // "Unknown model"')
used=$(printf '%s' "$input" | $JQ -r '.context_window.used_percentage // 0')
left=$(printf '%s' "$input" | $JQ -r '.context_window.remaining_percentage // empty')
in_tok_raw=$(printf '%s' "$input" | $JQ -r '.context_window.total_input_tokens // empty')
out_tok_raw=$(printf '%s' "$input" | $JQ -r '.context_window.total_output_tokens // empty')

used_i=$(printf '%.0f' "$used" 2>/dev/null || printf '0')
[ -n "$left" ] && left_i=$(printf '%.0f' "$left" 2>/dev/null) || left_i=$((100 - used_i))

fill=$((used_i / 10)); [ "$fill" -gt 10 ] && fill=10; [ "$fill" -lt 0 ] && fill=0
empty=$((10 - fill))
bar=$(printf '%*s' "$fill" '' | sed "s/ /$FIL/g")
bar="$bar$(printf '%*s' "$empty" '' | sed "s/ /$EMP/g")"

cwd=$(printf '%s' "$input" | $JQ -r '.workspace.current_dir // .cwd // empty')
project=$(printf '%s' "$input" | $JQ -r '.workspace.project_dir // empty')
dir=$(basename "${cwd:-/}")
repo=$(basename "${project:-}")
if [ -n "$repo" ] && [ "$repo" != "$dir" ]; then loc="$repo/$dir"; else loc="$dir"; fi

branch=''
if [ -n "$cwd" ]; then
  branch=$(git --no-optional-locks -C "$cwd" rev-parse --abbrev-ref HEAD 2>/dev/null)
  [ "$branch" = 'HEAD' ] && branch=$(git --no-optional-locks -C "$cwd" rev-parse --short HEAD 2>/dev/null)
fi

vim_mode=$(printf '%s' "$input" | $JQ -r '.vim.mode // empty')
[ "$vim_mode" = 'NORMAL' ] && vim_mode='N'
[ "$vim_mode" = 'INSERT' ] && vim_mode='I'

wt=$(printf '%s' "$input" | $JQ -r '.worktree.name // empty')
style=$(printf '%s' "$input" | $JQ -r '.output_style.name // empty')
[ "$style" = 'default' ] && style=''

five=$(printf '%s' "$input" | $JQ -r '.rate_limits.five_hour.used_percentage // empty')
week=$(printf '%s' "$input" | $JQ -r '.rate_limits.seven_day.used_percentage // empty')
agent=$(printf '%s' "$input" | $JQ -r '.agent.name // empty')

ctx_code='32'
[ "$used_i" -ge 50 ] && ctx_code='33'
[ "$used_i" -ge 75 ] && ctx_code='31'

out="$(c '1;36' "$model")"
out="$out $(c '2' "$SEP") $(c '1;34' "$loc")"
[ -n "$branch" ] && out="$out $(c '2' "$SEP") $(c '35' "$branch")"

if in_fmt=$(fmt "$in_tok_raw" 2>/dev/null) && out_fmt=$(fmt "$out_tok_raw" 2>/dev/null); then
  out="$out $(c '2' "$SEP") $(c '33' "tok ${in_fmt}${UP} ${out_fmt}${DN}")"
fi

out="$out $(c '2' "$SEP") $(c "$ctx_code" "ctx ${used_i}%") $(c "$ctx_code" "$bar") $(c '32' "${left_i}%")"

[ -n "$vim_mode" ] && out="$out $(c '2' "$SEP") $(c '1;35' "$vim_mode")"
[ -n "$wt" ] && out="$out $(c '2' "$SEP") $(c '36' "wt $wt")"
[ -n "$style" ] && out="$out $(c '2' "$SEP") $(c '2;37' "$style")"

if [ -n "$five" ] || [ -n "$week" ]; then
  rl=''
  [ -n "$five" ] && rl="5h$(printf '%.0f' "$five")%"
  [ -n "$week" ] && rl="$rl${rl:+ }7d$(printf '%.0f' "$week")%"
  out="$out $(c '2' "$SEP") $(c '31' "$rl")"
fi

[ -n "$agent" ] && out="$out $(c '2' "$SEP") $(c '36' "@$agent")"

printf '%s' "$out"
