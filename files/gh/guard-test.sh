guard=$1
failures=0

expect() {
  local want=$1 got
  shift
  got=$(REAL_GH=echo "$BASH" -eu "$guard" "$@" 2>/dev/null) || got=BLOCKED
  if [[ $got != "$want" ]]; then
    printf 'gh %s\n  want: %s\n  got:  %s\n' "$*" "$want" "$got" >&2
    failures=$((failures + 1))
  fi
}

expect "repo create demo --private" repo create demo
expect "repo new demo --private" repo new demo
expect "repo create demo --public --private" repo create demo --public
expect "repo create demo --private=false --private" repo create demo --private=false
expect "repo --help create --private" repo --help create

expect BLOCKED repo edit --visibility public
expect BLOCKED repo edit --visibility=public
expect BLOCKED repo edit dempe/demo --visibility PUBLIC
expect BLOCKED repo edit --visibility private --visibility public

expect "repo edit --visibility private" repo edit --visibility private
expect "repo edit --description public" repo edit --description public
expect "repo list dempe --visibility public" repo list dempe --visibility public
expect "pr create --title repo" pr create --title repo
expect "auth git-credential get" auth git-credential get
expect "" 

exit "$((failures > 0))"
