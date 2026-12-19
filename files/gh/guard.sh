words=()
for arg in "$@"; do
  [[ $arg == -* ]] || words+=("$arg")
done

case "${words[0]:-} ${words[1]:-}" in
  "repo create" | "repo new")
    set -- "$@" --private
    ;;
  "repo edit")
    previous=
    for arg in "$@"; do
      case "$previous ${arg,,}" in
        *" --visibility=public" | "--visibility public")
          echo "gh: making a repository public is blocked by files/gh/guard.sh in the home-manager config" >&2
          exit 1
          ;;
      esac
      previous=$arg
    done
    ;;
esac

exec "$REAL_GH" "$@"
