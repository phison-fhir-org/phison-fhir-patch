#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

C_BOLD=$'\033[1m'
C_GREEN=$'\033[1;32m'
C_CYAN=$'\033[1;36m'
C_RED=$'\033[1;31m'
C_NC=$'\033[0m'

log()     { printf "\n${C_CYAN}>>> %s${C_NC}\n" "$*"; }
success() { printf "${C_GREEN}[✓ OK]${C_NC} %s\n" "$*"; }
fail()    { printf "${C_RED}[✗ FAIL]${C_NC} %s\n" "$*"; }

TOTAL=2
PASS=0
FAIL_COUNT=0

run_patch() {
  local idx="$1" label="$2" script="$3"
  log "[${idx}/${TOTAL}] ${label}"
  if bash "${SCRIPT_DIR}/${script}"; then
    PASS=$((PASS + 1))
  else
    fail "${label}"
    FAIL_COUNT=$((FAIL_COUNT + 1))
  fi
}

printf "\n${C_BOLD}╔═══════════════════════════════════════════╗${C_NC}\n"
printf "${C_BOLD}║       Phison FHIR Platform Patches        ║${C_NC}\n"
printf "${C_BOLD}╚═══════════════════════════════════════════╝${C_NC}\n"

run_patch 1 "JWKS URI trailing dot"          "patch-jwt-policy.sh"
run_patch 2 "Keycloak fsGroup + volumeMounts" "patch-keycloak-tmp.sh"

printf "\n${C_BOLD}──────────────────────────────────────────${C_NC}\n"
printf "${C_GREEN}PASS=${PASS}${C_NC}  ${C_RED}FAIL=${FAIL_COUNT}${C_NC}  TOTAL=${TOTAL}\n"

if [[ "${FAIL_COUNT}" -gt 0 ]]; then
  printf "\n${C_RED}部分 patch 失敗，請檢查上方輸出${C_NC}\n"
  exit 1
else
  printf "\n${C_GREEN}全部 patch 完成${C_NC}\n"
fi
