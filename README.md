# phison-fhir-patch

Phison FHIR Platform 部署後的修補腳本集合。針對 `fhir` namespace 內既有資源，透過 `kubectl patch` 修正已知問題。

> **適用版本**：本版 patch 對應 **Phison hapi-fhir v1.5.2**。

## 內容

| 順序 | Patch | 腳本 | 說明 |
|------|-------|------|------|
| 1 | JWKS URI trailing dot | `patch/patch-jwt-policy.sh` | 修正 `fhir-jwt-policy` 與 `license-jwt-policy` 兩個 SecurityPolicy 的 JWKS URI |
| 2 | Keycloak fsGroup + volumeMounts | `patch/patch-keycloak-tmp.sh` | 修正 Keycloak emptyDir 權限與 volumeMounts |

## 使用方式

```bash
# 執行全部 patch（依序）
bash patch/main.sh

# 或單獨執行
bash patch/patch-jwt-policy.sh
bash patch/patch-keycloak-tmp.sh
```

`patch/main.sh` 會依序執行所有 patch，最後輸出 `PASS / FAIL / TOTAL` 統計；任一 patch 失敗時以 exit code 1 結束。

## Patch 說明

### 1. JWKS URI trailing dot — `patch-jwt-policy.sh`

修復 SecurityPolicy 的 JWKS URI。將 `fhir-jwt-policy`、`license-jwt-policy` 的 `spec.jwt.providers[0].remoteJWKS.uri` 改為：

```
http://keycloak-service.fhir.svc.cluster.local.:8080/auth/realms/phison-fhir/protocol/openid-connect/certs
```

重點在 `cluster.local.` 結尾的 trailing dot（fully-qualified domain），避免 DNS search-domain 補綴造成的解析問題。

### 2. Keycloak fsGroup + volumeMounts — `patch-keycloak-tmp.sh`

修復 Keycloak `emptyDir` 權限與 volumeMounts：

- `securityContext.fsGroup=1000`：讓 `emptyDir` 對 uid 1000 可寫
- 補回 `keycloak-tmp` volume 並掛載至 `/opt/keycloak/data/tmp`
- container `imagePullPolicy: IfNotPresent`

透過 Keycloak CR 的 `spec.unsupported.podTemplate` 覆寫 pod 設定。

## 前置需求

- `kubectl` 且 context 指向目標 cluster
- `fhir` namespace 內已部署對應的 SecurityPolicy 與 Keycloak 資源
- bash（腳本使用 `set -euo pipefail`）
