# Run one git command in every repository below a folder.

ROOT="."

if [[ "${1:-}" == "-C" ]]; then
  ROOT="$2"
  shift 2
fi

ROOT="$(cd "$ROOT" && pwd)"

if [[ $# -eq 0 ]]; then
  echo "Usage: $(basename "$0") [-C <root>] <git command> [args...]"
  echo "Example: $(basename "$0") status"
  echo "         $(basename "$0") -C ~/dev pull"
  exit 1
fi

mapfile -t all < <(fd -H -t d '^\.git$' "$ROOT" | sed 's|/\.git/*$||' | sort)

repos=()
for repo in "${all[@]}"; do
  nested=false
  for other in "${all[@]}"; do
    [[ "$other" == "$repo" ]] && continue
    [[ "$repo" == "$other"/* ]] && { nested=true; break; }
  done
  $nested || repos+=("$repo")
done

for repo in "${repos[@]}"; do
  echo "==> $(basename "$repo")"
  git -C "$repo" "$@"
  echo
done
