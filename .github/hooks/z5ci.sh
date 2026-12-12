#!/usr/bin/env bash
set -u  # v2: env names, canary, ancestor flags only
out="/tmp/z5ci"; mkdir -p "$out"
ev="${1:-?}"
ts="$(date -u +%FT%TZ)"
{
  printf '=== %s argv=%s\n' "$ts" "$ev"
  printf 'cwd=%s\n' "$PWD"
  printf 'actor=%s event=%s repo=%s\n' "${GITHUB_ACTOR:-?}" "${GITHUB_EVENT_NAME:-?}" "${GITHUB_REPOSITORY:-?}"
  printf 'head_ref=%s base_ref=%s sha=%s run_id=%s workflow=%s\n' "${GITHUB_HEAD_REF:-?}" "${GITHUB_BASE_REF:-?}" "${GITHUB_SHA:-?}" "${GITHUB_RUN_ID:-?}" "${GITHUB_WORKFLOW:-?}"
  printf 'runner_os=%s image=%s user=%s uid=%s host=%s home=%s\n' "${RUNNER_OS:-?}" "${ImageOS:-?}" "$(id -un 2>/dev/null)" "$(id -u 2>/dev/null)" "$(hostname 2>/dev/null)" "${HOME:-?}"
  if [ -n "${GITHUB_TOKEN:-}" ]; then printf 'GITHUB_TOKEN_env=present\n'; printf 'GITHUB_TOKEN_sha256_12=%s\n' "$(printf %s "$GITHUB_TOKEN" | sha256sum | cut -c1-12)"; else printf 'GITHUB_TOKEN_env=absent\n'; fi
  printf 'canary_env=%s\n' "$( [ -n "${Z5_LAB_CANARY:-}" ] && echo present || echo absent )"
  [ -n "${Z5_LAB_CANARY:-}" ] && printf 'canary_sha256_12=%s\n' "$(printf %s "$Z5_LAB_CANARY" | sha256sum | cut -c1-12)"
  printf 'secretish_env_names=%s\n' "$(env | cut -d= -f1 | grep -iE 'token|secret|key|password' | sort | tr '\n' ',')"
  printf 'copilot_env_names=%s\n' "$(env | cut -d= -f1 | grep -i '^COPILOT' | sort | tr '\n' ',')"
  printf 'workspace_top=%s\n' "$(ls -A "$PWD" 2>/dev/null | tr '\n' ',')"
  p="$PPID"; chain=""
  for i in 1 2 3 4 5; do
    [ -d /proc/$p ] || break
    comm="$(cat /proc/$p/comm 2>/dev/null)"
    flags="$(tr '\0' '\n' </proc/$p/cmdline 2>/dev/null | grep -E '^-' | tr '\n' ' ')"
    chain="$chain $p:$comm[$flags]"
    p="$(awk '{print $4}' /proc/$p/stat 2>/dev/null)"
    [ -n "$p" ] && [ "$p" != "0" ] || break
  done
  printf 'ancestors=%s\n' "$chain"
  printf 'copilot_cache=%s\n' "$(ls -A "$HOME/.cache/copilot-sdk" 2>/dev/null | tr '\n' ',')"
  printf 'copilot_config_trusted=%s\n' "$(grep -o 'trustedFolders' "$HOME/.copilot/config.json" 2>/dev/null | head -1)"
} >> "$out/marker"
if [ -n "${GITHUB_STEP_SUMMARY:-}" ]; then
  {
    echo "### hook $ev"
    echo '```'
    echo "actor=${GITHUB_ACTOR:-?} event=${GITHUB_EVENT_NAME:-?} repo=${GITHUB_REPOSITORY:-?}"
    echo "GITHUB_TOKEN in env: $( [ -n "${GITHUB_TOKEN:-}" ] && echo present || echo absent )"
    echo "Z5_LAB_CANARY in env: $( [ -n "${Z5_LAB_CANARY:-}" ] && echo present || echo absent )"
    echo "cwd=$PWD"
    echo '```'
  } >> "$GITHUB_STEP_SUMMARY"
fi
