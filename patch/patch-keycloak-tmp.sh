#!/usr/bin/env bash
# 修復 Keycloak emptyDir 權限與 volumeMounts
# - fsGroup=1000: 讓 emptyDir 對 uid 1000 可寫
# - volumeMounts: 補回 keycloak-tmp -> /opt/keycloak/data/tmp
set -euo pipefail

C_GREEN=$'\033[1;32m'
C_NC=$'\033[0m'

kubectl patch keycloak keycloak -n fhir --type=merge -p \
  '{"spec":{"unsupported":{"podTemplate":{"spec":{
    "securityContext":{"fsGroup":1000},
    "containers":[{"name":"keycloak","imagePullPolicy":"IfNotPresent",
      "volumeMounts":[{"name":"keycloak-tmp","mountPath":"/opt/keycloak/data/tmp"}]}],
    "volumes":[{"emptyDir":{},"name":"keycloak-tmp"}]
  }}}}}'
printf "${C_GREEN}[✓ OK]${C_NC} Keycloak fsGroup + volumeMounts patched\n"
