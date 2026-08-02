#!/usr/bin/env bash
# Cuida+ spec-approval gate — the machine-readable half of human-in-the-loop.
#
# A SPEC (docs/specs/*.spec.md) governs a feature via its YAML frontmatter:
#     status: approved | awaiting-approval | draft
#     feature_path: lib/features/<feature>
# Only a HUMAN sets status: approved. Agents never do.
#
# Two modes:
#   check-spec-approved.sh <feature_path>
#       Prints "APPROVED <spec>" and exits 0 if a governing spec is approved.
#       Prints "UNAPPROVED"/"NO-SPEC" and exits 1 otherwise.
#       The build agent runs this as gauntlet check #0 before writing feature code.
#
#   check-spec-approved.sh --staged
#       Scans staged lib/features/** changes; blocks (exit 1) only when a staged
#       path is governed by a spec whose status is NOT approved. Unknown paths just
#       warn. Fail-OPEN on any internal error (never wedge the repo).
set -uo pipefail

SPEC_DIR="docs/specs"

# Extract a frontmatter scalar (status/feature_path) from a spec file.
# Reads only the block between the first two '---' lines; strips comments/quotes.
frontmatter_value() {
  local file="$1" key="$2"
  awk -v key="$key" '
    NR==1 && $0!="---" { exit }              # no frontmatter
    NR==1 { infm=1; next }
    infm && $0=="---" { exit }
    infm {
      line=$0
      sub(/#.*/, "", line)                   # strip trailing comment
      if (line ~ "^"key":") {
        sub("^"key":[ \t]*", "", line)
        gsub(/^[ \t]+|[ \t]+$/, "", line)    # trim
        gsub(/^"|"$|^'"'"'|'"'"'$/, "", line)# strip quotes
        print line
        exit
      }
    }
  ' "$file" 2>/dev/null
}

# Find the spec whose feature_path is a prefix of the given path. Echo spec + status.
governing_spec() {
  local target="$1" spec fp
  [[ -d "$SPEC_DIR" ]] || return 1
  for spec in "$SPEC_DIR"/*.spec.md; do
    [[ -e "$spec" ]] || continue
    fp="$(frontmatter_value "$spec" feature_path)"
    [[ -n "$fp" ]] || continue
    if [[ "$target" == "$fp" || "$target" == "$fp"/* || "$fp" == "$target"/* ]]; then
      echo "$spec"
      return 0
    fi
  done
  return 1
}

check_one() {
  local target="$1" spec status
  spec="$(governing_spec "$target")" || { echo "NO-SPEC: no approved SPEC governs '$target'"; return 1; }
  status="$(frontmatter_value "$spec" status)"
  if [[ "$status" == "approved" ]]; then
    echo "APPROVED $spec"
    return 0
  fi
  echo "UNAPPROVED ($status): $spec governs '$target' but is not human-approved"
  return 1
}

case "${1:---help}" in
  --staged)
    # Fail-open wrapper: any unexpected error -> allow the commit, print a note.
    {
      staged="$(git diff --cached --name-only --diff-filter=ACMR -- 'lib/features/**' 2>/dev/null || true)"
      [[ -z "$staged" ]] && exit 0
      blocked=0
      declare -A seen=()
      while IFS= read -r f; do
        [[ -z "$f" ]] && continue
        # feature dir = lib/features/<feature>
        feat="$(printf '%s\n' "$f" | sed -n 's#^\(lib/features/[^/]*\).*#\1#p')"
        [[ -z "$feat" ]] && continue
        [[ -n "${seen[$feat]:-}" ]] && continue
        seen[$feat]=1
        if spec="$(governing_spec "$feat")"; then
          status="$(frontmatter_value "$spec" status)"
          if [[ "$status" != "approved" ]]; then
            echo "!! spec-gate: $feat governed by $spec (status: $status) — not human-approved."
            blocked=1
          fi
        else
          echo ">> spec-gate: no SPEC declares feature_path for $feat (warning only)."
        fi
      done <<< "$staged"
      exit "$blocked"
    } || { echo ">> spec-gate: internal error, failing open (commit allowed)."; exit 0; }
    ;;
  --help|-h|"")
    echo "usage: check-spec-approved.sh <feature_path> | --staged"
    exit 0
    ;;
  *)
    check_one "$1"
    ;;
esac
