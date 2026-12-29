#!/usr/bin/env bash
set -euo pipefail

usage() {
  echo "usage: drun.sh <slug> [problem file or text] [--max-rounds N] [--next]" >&2
  exit 2
}

die() {
  echo "drun: $*" >&2
  exit 1
}

SLUG=""
MAX_ROUNDS=3
NEXT_ONLY=0
PROBLEM_ARGS=()

while [ $# -gt 0 ]; do
  case "$1" in
    --max-rounds)
      [ $# -ge 2 ] || usage
      MAX_ROUNDS="$2"
      shift 2
      ;;
    --next)
      NEXT_ONLY=1
      shift
      ;;
    -h|--help)
      usage
      ;;
    *)
      if [ -z "$SLUG" ]; then
        SLUG="$1"
      else
        PROBLEM_ARGS+=("$1")
      fi
      shift
      ;;
  esac
done

[ -n "$SLUG" ] || usage
[[ "$MAX_ROUNDS" =~ ^[1-9][0-9]*$ ]] || die "--max-rounds must be a positive integer"

PLAN=".agents/plans/$SLUG"
DONE=".agents/completed-plans/$SLUG"

fm() {
  [ -f "$1" ] || return 0
  awk -v k="$2" '
    NR == 1 && $0 == "---" { inside = 1; next }
    inside && $0 == "---" { exit }
    inside && index($0, k ": ") == 1 { print substr($0, length(k) + 3); exit }
  ' "$1"
}

phases() {
  awk '
    /^### Phase [A-Z]/ {
      match($0, /Phase [A-Z]/)
      p = substr($0, RSTART + 6, 1)
      if (!(p in seen)) { seen[p] = 1; order[++n] = p }
      next
    }
    /^## / { p = "" }
    p != "" && /^- \[[ xX]\] \*\*T[0-9]+\*\*/ {
      if ($0 ~ /^- \[ \]/) unchecked[p]++; else checked[p]++
    }
    END {
      for (i = 1; i <= n; i++) {
        q = order[i]
        printf "%s %d %d\n", q, checked[q] + 0, unchecked[q] + 0
      }
    }
  ' "$PLAN/02-implementation.md"
}

older() {
  [[ "$1" < "$2" ]]
}

next_stage() {
  if [ -d "$DONE" ] && [ ! -d "$PLAN" ]; then
    echo "done"
    return
  fi
  [ -f "$PLAN/01-scope.md" ] || { echo "dscope"; return; }
  [ -f "$PLAN/02-implementation.md" ] || { echo "dplan"; return; }

  local plan_date check
  plan_date="$(fm "$PLAN/02-implementation.md" date)"
  check="$PLAN/03-plan-check.md"
  if [ ! -f "$check" ] || older "$(fm "$check" date)" "$plan_date"; then
    echo "dcheckplan"
    return
  fi
  if [ "$(fm "$check" result)" != "PASS" ]; then
    echo "dplan revise"
    return
  fi

  local current="" current_checked=0 last_done="" phase checked unchecked
  while read -r phase checked unchecked; do
    if [ -z "$current" ] && [ "$unchecked" -gt 0 ]; then
      current="$phase"
      current_checked="$checked"
    fi
    if [ "$unchecked" -eq 0 ] && [ "$checked" -gt 0 ]; then
      last_done="$phase"
    fi
  done < <(phases)

  if [ -z "$current" ] && [ -z "$last_done" ]; then
    echo "stuck: $PLAN/02-implementation.md has no tasks"
    return
  fi

  local report=""
  if [ -n "$last_done" ]; then
    report="$PLAN/04-verification-phase-$last_done.md"
    if [ -z "$current" ] || [ "$current_checked" -eq 0 ]; then
      if [ ! -f "$report" ] || older "$(fm "$report" date)" "$plan_date"; then
        echo "dcheckimpl"
        return
      fi
      if [ "$(fm "$report" result)" != "PASS" ]; then
        echo "dplan fixup $last_done"
        return
      fi
    fi
  fi

  if [ -z "$current" ]; then
    if [ "$(fm "$report" pending)" = "0" ]; then
      echo "dcompleteplan"
    else
      echo "stuck: $report lists pending requirements with every task checked"
    fi
    return
  fi

  echo "dexecuteplan"
}

git rev-parse --show-toplevel >/dev/null 2>&1 || die "not inside a git repository"
[ "$(git rev-parse --show-toplevel)" = "$(pwd -P)" ] || die "run from the repository root: $(git rev-parse --show-toplevel)"

if [ "$NEXT_ONLY" -eq 1 ]; then
  next_stage
  exit 0
fi

command -v claude >/dev/null 2>&1 || die "claude is not on PATH"
command -v jq >/dev/null 2>&1 || die "jq is not on PATH"

if [ ${#PROBLEM_ARGS[@]} -gt 0 ]; then
  [ ! -e "$PLAN/00-problem.md" ] || die "$PLAN/00-problem.md already exists; run without a problem to resume"
  [ ! -e "$DONE" ] || die "$DONE already exists"
  mkdir -p "$PLAN"
  if [ ${#PROBLEM_ARGS[@]} -eq 1 ] && [ -f "${PROBLEM_ARGS[0]}" ]; then
    cp "${PROBLEM_ARGS[0]}" "$PLAN/00-problem.md"
  else
    printf '%s\n' "${PROBLEM_ARGS[*]}" > "$PLAN/00-problem.md"
  fi
  git add -- "$PLAN/00-problem.md"
  git commit -q -m "Add $SLUG problem statement" -- "$PLAN/00-problem.md"
elif [ ! -d "$DONE" ]; then
  [ -f "$PLAN/00-problem.md" ] || die "$PLAN/00-problem.md does not exist; pass a problem to start a new plan"
fi

RUN="$(date -u +%Y%m%dT%H%M%SZ)-$$"
STATE_DIR="${XDG_STATE_HOME:-$HOME/.local/state}/drun"
LOG_DIR="$STATE_DIR/$(basename "$(pwd -P)")/$SLUG/$RUN"
SUMMARY="$LOG_DIR/summary.jsonl"
mkdir -p "$LOG_DIR"
chmod 700 "$STATE_DIR"
echo "drun: logs in $LOG_DIR"

declare -A ROUNDS=()
step=0
stage_running=0
agent_pid=""

final_result() {
  jq -Rnc 'reduce (inputs | fromjson? | select(type == "object" and .type == "result")) as $r (null; $r)' "$1"
}

stream_session() {
  jq -Rnr 'first(inputs | fromjson? | select(type == "object") | .session_id // empty)' "$1"
}

explain_stage() {
  local text
  text="$(final_result "$log" | jq -r '.result // empty')"
  [ -n "$text" ] || return 0
  printf 'drun: %s said:\n%s\n' "$stage" "$text" >&2
}

explain_report() {
  printf 'drun: summary of %s:\n' "$1" >&2
  awk '/^## / { inside = ($0 == "## Summary"); next } inside && NF' "$1" >&2
}

report_completion() {
  echo "drun: $SLUG is complete in $DONE"
  local report="" candidate notes
  for candidate in "$DONE"/04-verification-phase-*.md; do
    if [ -f "$candidate" ]; then report="$candidate"; fi
  done
  notes="$(fm "$report" notes)"
  if [[ "$notes" =~ ^[1-9][0-9]*$ ]]; then
    echo "drun: $notes non-blocking finding(s) to review in $report"
  fi
}

stage_verdict() {
  case "$stage" in
    dcheckplan) fm "$PLAN/03-plan-check.md" result ;;
    dcheckimpl)
      local report
      report="$(git diff --name-only "$before_head" HEAD -- "$PLAN" | grep '/04-verification-phase-' | tail -n 1)" || true
      if [ -n "$report" ]; then fm "$report" result; fi
      ;;
  esac
}

record_stage() {
  stage_running=0
  local shown_log="$log" verdict=""
  case "$log" in
    "$HOME"/*) shown_log="~${log#"$HOME"}" ;;
  esac
  if [ "$1" = "ok" ]; then verdict="$(stage_verdict)"; fi
  jq -nc \
    --arg run "$RUN" \
    --argjson step "$step" \
    --arg stage "$stage" \
    --arg detail "${detail:-}${detail2:+ $detail2}" \
    --arg status "$1" \
    --arg verdict "$verdict" \
    --arg session "$(stream_session "$log")" \
    --arg started "$started" \
    --argjson duration "$(( $(date +%s) - started_s ))" \
    --arg commits "$(git rev-list --reverse "$before_head..HEAD")" \
    --arg log "$shown_log" \
    --argjson result "$(final_result "$log")" '
    def blank_to_null: if . == "" then null else . end;
    def total(f): [$result.modelUsage[] | f // 0] | add;
    {
      run: $run,
      step: $step,
      stage: $stage,
      detail: ($detail | blank_to_null),
      agent: "claude",
      models: ($result.modelUsage // {} | keys),
      session_id: ($session | blank_to_null),
      started: $started,
      duration_s: $duration,
      turns: $result.num_turns,
      tokens: (
        if $result.modelUsage then {
          input: total(.inputTokens),
          cache_write: total(.cacheCreationInputTokens),
          cache_read: total(.cacheReadInputTokens),
          output: total(.outputTokens)
        } else null end
      ),
      cost_usd: $result.total_cost_usd,
      status: $status,
      verdict: ($verdict | blank_to_null),
      commits: ($commits | split("\n") | map(select(. != ""))),
      log: $log
    }' >> "$SUMMARY"
}

commit_summary() {
  [ -s "$SUMMARY" ] || return 0
  local dir="$PLAN"
  [ -d "$dir" ] || dir="$DONE"
  cat "$SUMMARY" >> "$dir/run-log.jsonl" &&
    git add -- "$dir/run-log.jsonl" &&
    git commit -q -m "Log $SLUG run" -- "$dir/run-log.jsonl"
}

finish() {
  local code=$?
  trap - EXIT
  trap '' INT TERM
  set +e
  if [ -n "$agent_pid" ]; then
    kill "$agent_pid" 2>/dev/null
    wait "$agent_pid" 2>/dev/null
  fi
  if [ "$stage_running" -eq 1 ]; then record_stage interrupted; fi
  commit_summary || echo "drun: could not commit the run summary; it is in $SUMMARY" >&2
  exit "$code"
}
trap finish EXIT
trap 'exit 130' INT
trap 'exit 143' TERM

run_agent() {
  claude -p "/$stage $SLUG" --permission-mode bypassPermissions \
    --output-format stream-json --verbose > "$log" 2> "${log%.jsonl}.stderr.log" &
  agent_pid=$!
  local code=0
  wait "$agent_pid" || code=$?
  agent_pid=""
  return "$code"
}

while :; do
  read -r stage detail detail2 <<< "$(next_stage)" || true

  report=""
  what=""
  case "$stage" in
    done)
      report_completion
      exit 0
      ;;
    stuck:)
      die "stopped: $detail $detail2"
      ;;
    dplan)
      if [ "${detail:-}" = "revise" ]; then
        key="revise"
        report="$PLAN/03-plan-check.md"
        what="plan check $report"
      elif [ "${detail:-}" = "fixup" ]; then
        key="fixup-$detail2"
        report="$PLAN/04-verification-phase-$detail2.md"
        what="phase $detail2 verification $report"
      else
        key=""
      fi
      if [ -n "$key" ]; then
        ROUNDS[$key]=$(( ${ROUNDS[$key]:-0} + 1 ))
        if [ "${ROUNDS[$key]}" -gt "$MAX_ROUNDS" ]; then
          explain_report "$report"
          die "stopped: $what still fails after $MAX_ROUNDS rounds"
        fi
      fi
      ;;
  esac

  step=$((step + 1))
  log="$LOG_DIR/$(printf '%02d' "$step")-$stage.jsonl"
  before_head="$(git rev-parse HEAD)"
  before_stage="$stage ${detail:-} ${detail2:-}"
  started="$(date -u +%Y-%m-%dT%H:%M:%SZ)"
  started_s="$(date +%s)"
  echo "drun: [$step] $stage${detail:+ ($detail${detail2:+ $detail2})}"

  : > "$log"
  stage_running=1
  if ! run_agent; then
    record_stage error
    explain_stage
    die "stopped: $stage exited with an error; see $log and ${log%.jsonl}.stderr.log"
  fi
  if [ "$(final_result "$log" | jq -r 'if . == null then "missing" else .is_error end')" != "false" ]; then
    record_stage error
    explain_stage
    die "stopped: $stage reported an error; see $log"
  fi

  if [ "$stage" = "dcompleteplan" ] && [ -d "$DONE" ] && [ ! -d "$PLAN" ]; then
    record_stage ok
    report_completion
    exit 0
  fi

  read -r a b c <<< "$(next_stage)" || true
  if [ "$(git rev-parse HEAD)" = "$before_head" ] && [ "$a ${b:-} ${c:-}" = "$before_stage" ]; then
    record_stage "no progress"
    if [ -n "$report" ]; then explain_report "$report"; fi
    explain_stage
    if [ -n "$what" ]; then die "stopped: dplan planned no fix for $what; see $log"; fi
    die "stopped: $stage made no progress; see $log"
  fi
  record_stage ok
done
