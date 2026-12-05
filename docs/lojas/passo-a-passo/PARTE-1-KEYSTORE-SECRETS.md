# Parte 1 — Gerar o keystore e cadastrar os secrets

Feito na sua máquina, uma única vez. O keystore é a identidade de assinatura
do app: **quem o perder nunca mais consegue atualizar o app**.

## 1. Gerar o keystore

Rode na pasta do projeto (ou onde guardar as chaves):

```bash
keytool -genkey -v -keystore release.keystore \
  -alias controle-financeiro \
  -keyalg RSA -keysize 2048 -validity 10000
```

Responda as perguntas (nome, organização etc.). Anote:

- **Senha do keystore** (store password)
- **Senha da chave** (key password — pode ser a mesma)
- **Alias**: `controle-financeiro`

## 2. Backup (obrigatório)

Copie o `release.keystore` para pelo menos um lugar seguro fora do
repositório: cofre de senhas (1Password/Vault), iCloud Drive, pen drive.
Confirme que consegue abrir o backup antes de prosseguir.

Nunca comite o arquivo no git (o `.gitignore` do projeto já protege).

## 3. Gerar o base64 do keystore

```bash
base64 -i release.keystore | pbcopy
```

O conteúdo vai para a área de transferência.

## 4. Cadastrar os secrets no GitHub

Acesse:
https://github.com/cesarbotas/controle-financeiro-cbtech-app/settings/secrets/actions
→ *New repository secret*, e crie:

| Secret | Valor |
|---|---|
| `ANDROID_KEYSTORE_BASE64` | conteúdo do base64 (pbcopy) |
| `ANDROID_KEY_ALIAS` | `controle-financeiro` |
| `ANDROID_KEY_PASSWORD` | senha da chave |
| `ANDROID_STORE_PASSWORD` | senha do keystore |
| `PLAY_SERVICE_ACCOUNT_BASE64` | só na Parte 2 (base64 do JSON) |

## Como o CI usa isso

O workflow `android-release.yml` decodifica o keystore, escreve
`android/key.properties` e assina o AAB no build. Nada disso fica versionado.

## Saída

- [ ] `release.keystore` gerado e com backup confirmado
- [ ] 4 secrets Android cadastrados no GitHub
- [ ] Senhas guardadas em local seguro
