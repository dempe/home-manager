#!/usr/bin/env bats

setup() {
  DRUN="$BATS_TEST_DIRNAME/drun.sh"
  export HOME="$BATS_TEST_TMPDIR/home"
  export XDG_STATE_HOME="$HOME/state"
  export TMPDIR="$BATS_TEST_TMPDIR/tmp"
  export GIT_CONFIG_NOSYSTEM=1
  export GIT_CONFIG_GLOBAL="$BATS_TEST_TMPDIR/gitconfig"
  mkdir -p "$HOME" "$TMPDIR" "$BATS_TEST_TMPDIR/bin" "$BATS_TEST_TMPDIR/repo"
  git config --file "$GIT_CONFIG_GLOBAL" user.name test
  git config --file "$GIT_CONFIG_GLOBAL" user.email test@example.com
  git config --file "$GIT_CONFIG_GLOBAL" init.defaultBranch main
  write_fake_claude
  export PATH="$BATS_TEST_TMPDIR/bin:$PATH"
  cd "$BATS_TEST_TMPDIR/repo"
  git init -q
  git commit -q --allow-empty -m "Start"
  PLAN=.agents/plans/demo
  DONE=.agents/completed-plans/demo
  LOGS="$XDG_STATE_HOME/drun/repo/demo"
}

write_fake_claude() {
  cat > "$BATS_TEST_TMPDIR/bin/claude" <<'FAKE'
#!/usr/bin/env bash
set -euo pipefail
[[ " $* " == *" --output-format stream-json "* && " $* " == *" --verbose "* ]] || {
  echo "expected a verbose JSON stream" >&2
  exit 9
}
read -r stage slug <<< "$2"
stage="${stage#/}"
plan=".agents/plans/$slug"
now="2026-01-01 00:00:00"
echo "stderr from $stage" >&2
echo '{"type":"system","subtype":"init","session_id":"session-'"$stage"'"}'
echo '{"type":"user","message":{"content":[{"type":"tool_result","is_error":true}]}}'

if [ "${FAKE_HANG:-}" = "$stage" ]; then
  echo $$ > "$HOME/claude.pid"
  exec sleep 60
fi
if [ "${FAKE_CRASH:-}" = "$stage" ]; then
  echo '{"type":"assi'
  exit 1
fi

is_error=false
if [ "${FAKE_ERROR:-}" = "$stage" ]; then
  is_error=true
elif [ "${FAKE_IDLE:-}" != "$stage" ]; then
  case "$stage" in
    dscope) printf -- '---\ndate: %s\n---\n' "$now" > "$plan/01-scope.md" ;;
    dplan) printf -- '---\ndate: %s\n---\n### Phase A\n- [ ] **T0** task\n' "$now" > "$plan/02-implementation.md" ;;
    dcheckplan) printf -- '---\ndate: %s\nresult: PASS\n---\n' "$now" > "$plan/03-plan-check.md" ;;
    dexecuteplan) sed 's/- \[ \]/- [x]/' "$plan/02-implementation.md" > "$HOME/plan" && cp "$HOME/plan" "$plan/02-implementation.md" ;;
    dcheckimpl) printf -- '---\ndate: %s\nresult: %s\npending: 0\nnotes: %s\n---\n\n## Summary\n\nVerdict from the report.\n\n## Requirements\n\nDetails.\n' "$now" "${FAKE_VERDICT:-PASS}" "${FAKE_NOTES:-0}" > "$plan/04-verification-phase-A.md" ;;
    dcompleteplan) mkdir -p .agents/completed-plans && git mv "$plan" ".agents/completed-plans/$slug" ;;
  esac
  git add -A
  git commit -q --allow-empty -m "Run $stage"
fi
echo '{"type":"result","is_error":'"$is_error"',"session_id":"session-'"$stage"'","num_turns":2,"result":"Explanation from '"$stage"'.\\nSecond line.","total_cost_usd":0.5,"modelUsage":{"model-a":{"inputTokens":1,"outputTokens":2,"cacheReadInputTokens":3,"cacheCreationInputTokens":4},"model-b":{"inputTokens":10,"outputTokens":20,"cacheReadInputTokens":30,"cacheCreationInputTokens":40}}}'
FAKE
  chmod +x "$BATS_TEST_TMPDIR/bin/claude"
}

@test "a complete run archives a committed summary with one line per stage" {
  run bash "$DRUN" demo "a problem"
  echo "$output"
  [ "$status" -eq 0 ]
  [ "$(jq -r .stage "$DONE/run-log.jsonl" | paste -sd' ')" = "dscope dplan dcheckplan dexecuteplan dcheckimpl dcompleteplan" ]
  [ "$(jq -r .status "$DONE/run-log.jsonl" | sort -u)" = "ok" ]
  [ -z "$(git status --porcelain)" ]
  [ "$(git log --format=%s | grep -c '^Log demo run$')" -eq 1 ]
}

@test "a summary line describes its stage" {
  run bash "$DRUN" demo "a problem"
  [ "$status" -eq 0 ]
  line="$(jq -c 'select(.stage == "dcheckplan")' "$DONE/run-log.jsonl")"
  echo "$line"
  jq -e '.agent == "claude" and .step == 3 and .verdict == "PASS"' <<< "$line"
  jq -e '.session_id == "session-dcheckplan" and .turns == 2 and .cost_usd == 0.5' <<< "$line"
  jq -e '.models == ["model-a", "model-b"]' <<< "$line"
  jq -e '.tokens == {input: 11, cache_write: 44, cache_read: 33, output: 22}' <<< "$line"
  jq -e '.duration_s >= 0 and (.started | test("^[0-9-]+T[0-9:]+Z$"))' <<< "$line"
  [ "$(git log -1 --format=%s "$(jq -r '.commits[0]' <<< "$line")")" = "Run dcheckplan" ]
  [ "$(jq '.commits | length' <<< "$line")" -eq 1 ]
}

@test "raw streams are private, outside the repository and free of stderr" {
  run bash "$DRUN" demo "a problem"
  [ "$status" -eq 0 ]
  log="$(jq -r 'select(.stage == "dscope") | .log' "$DONE/run-log.jsonl")"
  [[ "$log" == "~/"* ]]
  log="$HOME/${log#\~/}"
  [[ "$log" == "$LOGS/"*"/01-dscope.jsonl" ]]
  [ "$(jq -s length "$log")" -eq 3 ]
  grep -q "stderr from dscope" "${log%.jsonl}.stderr.log"
  [[ "$(ls -ld "$XDG_STATE_HOME/drun")" == drwx------* ]]
}

@test "an error in the final result stops the run and is logged" {
  FAKE_ERROR=dplan run bash "$DRUN" demo "a problem"
  [ "$status" -eq 1 ]
  [[ "$output" == *"dplan reported an error"* ]]
  [ "$(jq -r .status "$PLAN/run-log.jsonl" | paste -sd' ')" = "ok error" ]
  [ -z "$(git status --porcelain)" ]
}

@test "a crash with a truncated stream is logged" {
  FAKE_CRASH=dplan run bash "$DRUN" demo "a problem"
  [ "$status" -eq 1 ]
  [[ "$output" == *"dplan exited with an error"* ]]
  jq -se '.[1] | .status == "error" and .session_id == "session-dplan" and .cost_usd == null and .tokens == null' "$PLAN/run-log.jsonl"
}

@test "a stage without progress stops the run and is logged" {
  FAKE_IDLE=dplan run bash "$DRUN" demo "a problem"
  [ "$status" -eq 1 ]
  [[ "$output" == *"dplan made no progress"* ]]
  jq -se '.[1] | .status == "no progress" and .commits == []' "$PLAN/run-log.jsonl"
}

@test "a stage that stops the run has its own explanation printed" {
  FAKE_IDLE=dplan run bash "$DRUN" demo "a problem"
  [ "$status" -eq 1 ]
  [[ "$output" == *"Explanation from dplan."* ]]
  [[ "$output" == *"Second line."* ]]
  FAKE_ERROR=dplan run bash "$DRUN" demo
  [ "$status" -eq 1 ]
  [[ "$output" == *"Explanation from dplan."* ]]
}

@test "a failed verification without a planned fix names the report and its summary" {
  FAKE_VERDICT=FAIL FAKE_NOTES=0 run bash "$DRUN" demo "a problem" --max-rounds 1
  [ "$status" -eq 1 ]
  FAKE_IDLE=dplan run bash "$DRUN" demo
  echo "$output"
  [ "$status" -eq 1 ]
  [[ "$output" == *"dplan planned no fix for phase A verification $PLAN/04-verification-phase-A.md"* ]]
  [[ "$output" == *"Verdict from the report."* ]]
  [[ "$output" == *"Explanation from dplan."* ]]
}

@test "running out of rounds prints the summary of the failing report" {
  FAKE_VERDICT=FAIL run bash "$DRUN" demo "a problem" --max-rounds 1
  echo "$output"
  [ "$status" -eq 1 ]
  [[ "$output" == *"still fails after 1 rounds"* ]]
  [[ "$output" == *"Verdict from the report."* ]]
  [[ "$output" != *"Details."* ]]
}

@test "completion points to non-blocking findings only when there are any" {
  FAKE_NOTES=2 run bash "$DRUN" demo "a problem"
  [ "$status" -eq 0 ]
  [[ "$output" == *"2 non-blocking finding(s) to review in $DONE/04-verification-phase-A.md"* ]]
  run bash "$DRUN" other "a problem"
  [ "$status" -eq 0 ]
  [[ "$output" != *"non-blocking"* ]]
}

@test "resuming keeps earlier logs and appends to the summary" {
  FAKE_ERROR=dplan run bash "$DRUN" demo "a problem"
  [ "$status" -eq 1 ]
  run bash "$DRUN" demo
  [ "$status" -eq 0 ]
  [ "$(jq -r .run "$DONE/run-log.jsonl" | sort -u | wc -l)" -eq 2 ]
  [ "$(jq -s length "$DONE/run-log.jsonl")" -eq 7 ]
  [ "$(find "$LOGS" -name '*-*.jsonl' | wc -l)" -eq 7 ]
}

@test "terminating a run stops the agent and logs the stage" {
  FAKE_HANG=dplan bash "$DRUN" demo "a problem" 3>&- &
  pid=$!
  for _ in $(seq 100); do [ -s "$HOME/claude.pid" ] && break; sleep 0.1; done
  kill -TERM "$pid"
  code=0
  wait "$pid" || code=$?
  [ "$code" -eq 143 ]
  ! kill -0 "$(cat "$HOME/claude.pid")"
  jq -se '.[1] | .status == "interrupted" and .stage == "dplan"' "$PLAN/run-log.jsonl"
  [ -z "$(git status --porcelain)" ]
}
