# Relação de Secrets e Variáveis

## Onde ficam

GitHub → repositório → **Settings → Secrets and variables → Actions**.
Nada disto é versionado; o workflow recebe por `${{ secrets.NOME }}`.

## Por workflow

### `terraform.yml`

| Secret | Como gerar |
|---|---|
| `TF_API_TOKEN` | app.terraform.io → User Settings → Tokens (API) |
| `GH_RULESET_TOKEN` | GitHub → Developer settings → PAT (classic), escopo `repo` |

### `android-release.yml`

| Secret | Como gerar |
|---|---|
| `ANDROID_KEYSTORE_BASE64` | `keytool -genkey ...` + `base64 -i release.keystore` |
| `ANDROID_KEY_ALIAS` | alias usado no keytool |
| `ANDROID_KEY_PASSWORD` | senha da chave |
| `ANDROID_STORE_PASSWORD` | senha do keystore |
| `PLAY_SERVICE_ACCOUNT_BASE64` | Service account Google Cloud (Release Manager no Play) + `base64 -i sa.json` |

### `ios-release.yml` (aguardando conta Apple)

| Secret | Como gerar |
|---|---|
| `IOS_P12_BASE64` | Certificado Apple Distribution exportado em .p12 → `base64 -i cert.p12` |
| `IOS_P12_PASSWORD` | senha definida na exportação |
| `IOS_MOBILEPROVISION_BASE64` | Provisioning profile de App Store → `base64 -i profile.mobileprovision` |
| `ASC_KEY_BASE64` | Chave .p8 do App Store Connect → `base64 -i AuthKey.p8` |
| `ASC_KEY_ID` | exibido na criação da chave |
| `ASC_ISSUER_ID` | App Store Connect → Users and Access → Integrations |

### `pages.yml` e `release.yml`

Não exigem secrets (usam o `GITHUB_TOKEN` automático). Pages precisa estar
habilitado em Settings → Pages com fonte "GitHub Actions".

## Arquivos que NÃO são versionados (protegidos pelo .gitignore)

- `android/key.properties` — caminho/alias/senhas do keystore
- `android/app/release.keystore` — chave de assinatura Android
- `play-service-account.json`, `*.p8`, `*.p12`, `*.mobileprovision`

## Rotação

- PAT GitHub e tokens TFC: rotacionáveis a qualquer momento (recriar e
  atualizar o secret)
- Keystore Android: **não** pode trocar após o primeiro publish sem o
  programa de reset de chave do Google — trate como permanente
- Certificados Apple: renováveis anualmente; atualizar secrets
