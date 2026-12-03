# Publicação Android — Google Play Store

A taxa da conta developer já foi paga. Faltam os passos abaixo, na ordem.

## 1. Criar o app no Play Console

1. Acesse https://play.google.com/console
2. **Criar app**: nome "Controle Financeiro", idioma pt-BR, app (não jogo)
3. Pagamento/assinatura: já ativo

## 2. Gerar o keystore de release (uma única vez)

```bash
keytool -genkey -v -keystore release.keystore \
  -alias controle-financeiro \
  -keyalg RSA -keysize 2048 -validity 10000
```

Guarde senha, alias e **backup do arquivo** fora do repositório (perder o
keystore = não poder atualizar o app nunca mais).

## 3. Criar a service account (upload via API)

1. Google Cloud Console → criar projeto (ou usar o vinculado ao Play)
2. IAM & Admin → Service Accounts → criar conta
3. Gerar chave JSON para essa conta
4. Play Console → Setup → **API access** → vincular a service account com
   papel de **Release Manager**
5. Base64 do JSON:

```bash
base64 -i service-account.json | pbcopy   # → secret PLAY_SERVICE_ACCOUNT_BASE64
```

## 4. Cadastrar os secrets no GitHub

Repo → Settings → Secrets and variables → Actions:

- `ANDROID_KEYSTORE_BASE64` — `base64 -i release.keystore`
- `ANDROID_KEY_ALIAS` — `controle-financeiro`
- `ANDROID_KEY_PASSWORD` — senha da chave
- `ANDROID_STORE_PASSWORD` — senha do keystore
- `PLAY_SERVICE_ACCOUNT_BASE64` — base64 do JSON da service account

## 5. Configurar identidade do app

O applicationId é `com.cbtech.controlefinanceiro.controle_financeiro`
(`android/app/build.gradle.kts`). Se preferir um ID mais curto (ex.:
`com.cbtech.controlefinanceiro`), mude **antes** do primeiro upload — depois
não pode mais trocar.

## 6. Store listing (uma vez)

No Play Console → Store listing, prepare:

- Nome curto (30) e descrição completa (4000)
- Descrição curta (80)
- Ícone 512x512 PNG
- Feature graphic 1024x500
- 2+ screenshots de celular
- Política de privacidade (URL obrigatória) — como o app é 100% offline,
  uma página simples no GitHub Pages serve

## 7. Primeira subida

1. Aumente a versão no `pubspec.yaml` se necessário
2. `git tag v1.0.0 && git push origin v1.0.0`
3. O workflow `android-release.yml` sobe o AAB na **faixa interna**
4. No Play Console: faixa interna → revisar → avançar para produção
   (teste fechado/aberto é opcional)
5. Preencher a declaração de anúncios/permissões e enviar para revisão

## IDs e assinatura na arquitetura

- `android/app/build.gradle.kts` lê `android/key.properties` (não versionado)
- No CI, o workflow decodifica o keystore e escreve o `key.properties`
  automaticamente antes do `flutter build appbundle`
