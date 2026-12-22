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

LOG_DIR="${TMPDIR:-/tmp}/drun-$SLUG"
mkdir -p "$LOG_DIR"
echo "drun: logs in $LOG_DIR"

declare -A ROUNDS=()
step=0

while :; do
  read -r stage detail detail2 <<< "$(next_stage)" || true

  case "$stage" in
    done)
      echo "drun: $SLUG is complete in $DONE"
      exit 0
      ;;
    stuck:)
      die "stopped: $detail $detail2"
      ;;
    dplan)
      if [ "${detail:-}" = "revise" ]; then
        key="revise"
        what="plan check $PLAN/03-plan-check.md"
      elif [ "${detail:-}" = "fixup" ]; then
        key="fixup-$detail2"
        what="phase $detail2 verification $PLAN/04-verification-phase-$detail2.md"
      else
        key=""
      fi
      if [ -n "$key" ]; then
        ROUNDS[$key]=$(( ${ROUNDS[$key]:-0} + 1 ))
        [ "${ROUNDS[$key]}" -le "$MAX_ROUNDS" ] || die "stopped: $what still fails after $MAX_ROUNDS rounds"
      fi
      ;;
  esac

  step=$((step + 1))
  log="$LOG_DIR/$(printf '%02d' "$step")-$stage.log"
  before_head="$(git rev-parse HEAD)"
  before_stage="$stage ${detail:-} ${detail2:-}"
  echo "drun: [$step] $stage${detail:+ ($detail${detail2:+ $detail2})}"

  if ! claude -p "/$stage $SLUG" --permission-mode bypassPermissions --output-format json > "$log" 2>&1; then
    die "stopped: $stage exited with an error; see $log"
  fi
  if grep -q '"is_error"[[:space:]]*:[[:space:]]*true' "$log"; then
    die "stopped: $stage reported an error; see $log"
  fi

  if [ "$stage" = "dcompleteplan" ] && [ -d "$DONE" ] && [ ! -d "$PLAN" ]; then
    echo "drun: $SLUG is complete in $DONE"
    exit 0
  fi

  read -r a b c <<< "$(next_stage)" || true
  if [ "$(git rev-parse HEAD)" = "$before_head" ] && [ "$a ${b:-} ${c:-}" = "$before_stage" ]; then
    die "stopped: $stage made no progress; see $log"
  fi
done
