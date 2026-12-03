# CI/CD — Workflows e Secrets

## Workflows

| Workflow | Gatilho | O que faz |
|---|---|---|
| `pages.yml` | push na `main` | Analyze + testes + build web + deploy no GitHub Pages |
| `terraform.yml` | PR (paths `terraform/infra/**`) | fmt, init, validate e **plan** (anexado ao summary do PR) |
| `terraform.yml` | push na `main` (paths) ou manual | **apply** dos rulesets |
| `release.yml` | tag `v*` | Build web, zip e GitHub Release com notes |
| `android-release.yml` | tag `v*` ou manual | Build AAB assinado + upload para faixa do Play |
| `ios-release.yml` | tag `v*` ou manual | Build IPA (runner macOS) + upload para TestFlight |

## Secrets exigidos

### Terraform (rulesets)

| Secret | Descrição |
|---|---|
| `TF_API_TOKEN` | Token de API do app.terraform.io (org com o workspace) |
| `GH_RULESET_TOKEN` | PAT GitHub com escopo `repo` para gerenciar rulesets |

### Android (Play Store)

| Secret | Descrição |
|---|---|
| `ANDROID_KEYSTORE_BASE64` | Keystore de release em base64 |
| `ANDROID_KEY_ALIAS` | Alias da chave |
| `ANDROID_KEY_PASSWORD` | Senha da chave |
| `ANDROID_STORE_PASSWORD` | Senha do keystore |
| `PLAY_SERVICE_ACCOUNT_BASE64` | JSON da service account (Google Cloud/Play) em base64 |

### iOS (App Store) — pendente até ter a conta Apple Developer

| Secret | Descrição |
|---|---|
| `IOS_P12_BASE64` | Certificado Apple Distribution (.p12) em base64 |
| `IOS_P12_PASSWORD` | Senha do certificado |
| `IOS_MOBILEPROVISION_BASE64` | Provisioning profile de distribuição |
| `ASC_KEY_BASE64` | Chave .p8 do App Store Connect |
| `ASC_KEY_ID` | ID da chave |
| `ASC_ISSUER_ID` | Issuer ID da conta |

## Variáveis (Settings → Secrets and variables → Variables)

| Variável | Uso |
|---|---|
| `PLAY_TRACK` (opcional) | Faixa padrão quando manual: internal/alpha/beta/production |

## Ferramentas de cada workflow

- Flutter: `subosito/flutter-action@v2` (com cache)
- Terraform: `hashicorp/setup-terraform@v3`
- Upload Play: `r0adkll/upload-google-play@v1`
- Runner iOS: `macos-15` com Xcode 16

## Geração do keystore Android (uma vez)

```bash
keytool -genkey -v -keystore release.keystore \
  -alias controle-financeiro \
  -keyalg RSA -keysize 2048 -validity 10000
```

Em seguida:

```bash
base64 -i release.keystore | pbcopy   # → secret ANDROID_KEYSTORE_BASE64
```

Preencha também `ANDROID_KEY_ALIAS`, `ANDROID_KEY_PASSWORD`,
`ANDROID_STORE_PASSWORD` e gere a service account (ver
[docs/lojas/PLAY_STORE.md](../lojas/PLAY_STORE.md)).

## Flow de publicação

1. Desenvolver em branch de feature
2. PR para `main` → analyze/testes + Terraform Plan (se mexeu em `terraform/`)
3. 1 aprovação + checks verdes → merge
4. Deploy web automático (Pages)
5. Para lojas: `git tag v1.0.0 && git push --tags` → build Android e iOS
   e upload para a faixa interna/TestFlight
6. Rever no console da loja e promover para produção
