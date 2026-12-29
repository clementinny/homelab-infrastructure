# shellcheck shell=bash
pass() { printf '\033[1;32mPASS\033[0m %s\n' "$*"; [ -z "${GITHUB_STEP_SUMMARY:-}" ] || echo "- ✅ $*" >> "$GITHUB_STEP_SUMMARY"; }
fail() { printf '\033[1;31mFAIL\033[0m %s\n' "$*"; exit 1; }
wait_for() { # SECONDS DESCRIPTION COMMAND...
  local limit=$1 what=$2 start=$SECONDS; shift 2
  until "$@"; do
    [ $((SECONDS - start)) -lt "$limit" ] || fail "$what (waited ${limit}s)"
    sleep 3
  done
  pass "$what after $((SECONDS - start))s"
}
load_env() {
  set -a
  # shellcheck source=/dev/null
  . ./.env
  set +a
}
