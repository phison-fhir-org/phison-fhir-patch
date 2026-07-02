#!/usr/bin/env bash
# 修復 SecurityPolicy JWKS URI trailing dot
set -euo pipefail

C_GREEN=$'\033[1;32m'
C_NC=$'\033[0m'

for policy in fhir-jwt-policy license-jwt-policy; do
  kubectl patch securitypolicy "$policy" -n fhir --type=json \
    -p='[{"op":"replace","path":"/spec/jwt/providers/0/remoteJWKS/uri",
          "value":"http://keycloak-service.fhir.svc.cluster.local.:8080/auth/realms/phison-fhir/protocol/openid-connect/certs"}]'
  printf "${C_GREEN}[✓ OK]${C_NC} %s patched\n" "$policy"
done
