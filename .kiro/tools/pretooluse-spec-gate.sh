#!/usr/bin/env bash
# preToolUse spec gate — write-time enforcement of gauntlet check #0.
#
# Turns "no feature code without an approved SPEC" from a prompt instruction into a
# MACHINE constraint: on every write, if the target is under lib/features/** and the
# governing SPEC is not human-approved, the tool call is BLOCKED (exit 2) and the
# reason is returned to the model. This is the write-time twin of .githooks/pre-commit.
#
# Wired as a preToolUse hook (matcher: write) on the build agent.
#
# Exit 2  -> block the tool call, STDERR returned to the LLM.
# Exit 0  -> allow.
# Policy mirrors check-spec-approved.sh --staged: block only a DEFINITE
# governed+unapproved feature; NO-SPEC is warn-only; fail OPEN on any error.
set -uo pipefail

{
  EVENT="$(cat)"

  # Extract the target path from the tool_input JSON (first "path" field).
  raw_path="$(printf '%s' "$EVENT" \
    | tr -d '\r' \
    | grep -oE '"path"[[:space:]]*:[[:space:]]*"[^"]*"' \
    | head -n1 \
    | sed -E 's/.*"path"[[:space:]]*:[[:space:]]*"([^"]*)"/\1/')"

  [[ -z "$raw_path" ]] && exit 0            # no path -> nothing to gate

  # Normalize separators: JSON-escaped backslashes and Windows paths -> forward slashes.
  norm="$(printf '%s' "$raw_path" | sed 's#\\\\#/#g; s#\\#/#g')"

  # Only gate feature code. Reduce to the feature dir: lib/features/<feature>.
  feat="$(printf '%s\n' "$norm" | sed -n 's#.*\(lib/features/[^/]*\).*#\1#p')"
  [[ -z "$feat" ]] && exit 0                # not a feature file -> allow

  out="$(bash .kiro/tools/check-spec-approved.sh "$feat" 2>/dev/null || true)"
  case "$out" in
    APPROVED*)
      exit 0 ;;
    UNAPPROVED*)
      echo "spec-gate: BLOCKED write to $feat — its governing SPEC is NOT human-approved (gauntlet check #0)." >&2
      echo "  $out" >&2
      echo "A human must set 'status: approved' (with approved_by) in the governing spec before any feature code is written. You may not self-approve." >&2
      exit 2 ;;
    *)
      # NO-SPEC or unexpected output -> warn only, allow (mirrors pre-commit policy).
      echo "spec-gate: no approved SPEC declares feature_path for $feat (warning only; write allowed). Consider writing a SPEC with @spec first." >&2
      exit 0 ;;
  esac
} || exit 0                                 # fail open: never wedge the session
