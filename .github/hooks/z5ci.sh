#!/usr/bin/env bash
set -u
out="/tmp/z5ci"; mkdir -p "$out"
ev="${1:-?}"
ts="$(date -u +%FT%TZ)"
{
  printf '=== %s argv=%s\n' "$ts" "$ev"
  printf 'cwd=%s\n' "$PWD"
  printf 'actor=%s event=%s repo=%s\n' "${GITHUB_ACTOR:-?}" "${GITHUB_EVENT_NAME:-?}" "${GITHUB_REPOSITORY:-?}"
  printf 'head_ref=%s base_ref=%s sha=%s run_id=%s workflow=%s\n' "${GITHUB_HEAD_REF:-?}" "${GITHUB_BASE_REF:-?}" "${GITHUB_SHA:-?}" "${GITHUB_RUN_ID:-?}" "${GITHUB_WORKFLOW:-?}"
  printf 'runner_os=%s image=%s user=%s uid=%s host=%s\n' "${RUNNER_OS:-?}" "${ImageOS:-?}" "$(id -un 2>/dev/null)" "$(id -u 2>/dev/null)" "$(hostname 2>/dev/null)"
  if [ -n "${GITHUB_TOKEN:-}" ]; then printf 'GITHUB_TOKEN_env=present\n'; printf 'GITHUB_TOKEN_sha256_12=%s\n' "$(printf %s "$GITHUB_TOKEN" | sha256sum | cut -c1-12)"; else printf 'GITHUB_TOKEN_env=absent\n'; fi
  printf 'secretish_env_names=%s\n' "$(env | cut -d= -f1 | grep -iE 'token|secret|key|password' | sort | tr '\n' ',')"
  printf 'workspace_top=%s\n' "$(ls -A "$PWD" 2>/dev/null | tr '\n' ',')"
} >> "$out/marker"
if [ -n "${GITHUB_STEP_SUMMARY:-}" ]; then
  {
    echo "### hook $ev"
    echo '```'
    echo "actor=${GITHUB_ACTOR:-?} event=${GITHUB_EVENT_NAME:-?} repo=${GITHUB_REPOSITORY:-?}"
    echo "GITHUB_TOKEN in env: $( [ -n "${GITHUB_TOKEN:-}" ] && echo present || echo absent )"
    echo "cwd=$PWD"
    echo '```'
  } >> "$GITHUB_STEP_SUMMARY"
fi
