# Plano de publicação na Play Store — v1.0.0

Estado do repo: pipeline `android-release.yml` pronto (build AAB + deploy via
service account, faixa interna por padrão em tag). Versão já em `1.0.0+1`.
Falta tudo que é setup manual (keystore, secrets, Play Console, listing).

> Passo a passo detalhado, separado por partes:
> [`passo-a-passo/`](passo-a-passo/README.md)

## Decisão 0 — applicationId (BLOQUEANTE, decidir antes de tudo)

RESOLVIDO: PR `chore/application-id-limpo` muda o ID para
`com.cbtech.controlefinanceiro` (namespace + applicationId no
`build.gradle.kts`, package do `MainActivity.kt` e `packageName` do
workflow `android-release.yml`).

- [x] Merge do PR antes de qualquer upload
- [x] Nenhuma mudança futura de ID é possível após o primeiro upload

## Fase 1 — Keystore e secrets (local, ~15 min)

- [ ] Gerar o keystore (comando do `docs/lojas/PLAY_STORE.md` §2):

```bash
keytool -genkey -v -keystore release.keystore \
  -alias controle-financeiro \
  -keyalg RSA -keysize 2048 -validity 10000
```

- [ ] Guardar backup do `release.keystore` FORA do repo (iCloud/1Password/pen
      drive). Sem ele, o app nunca mais é atualizável.
- [ ] `base64 -i release.keystore | pbcopy` → secret `ANDROID_KEYSTORE_BASE64`
- [ ] Secrets no GitHub (Settings → Secrets and variables → Actions):
  - [ ] `ANDROID_KEYSTORE_BASE64`
  - [ ] `ANDROID_KEY_ALIAS` = `controle-financeiro`
  - [ ] `ANDROID_KEY_PASSWORD`
  - [ ] `ANDROID_STORE_PASSWORD`
  - [ ] `PLAY_SERVICE_ACCOUNT_BASE64` (gerada na Fase 2)

## Fase 2 — Play Console e service account (~30 min)

- [ ] https://play.google.com/console → **Criar app**: "Controle Financeiro",
      pt-BR, app (conta de pagamento já ativa)
- [ ] Google Cloud Console → IAM & Admin → Service Accounts → criar conta
- [ ] Gerar chave JSON da service account
- [ ] Play Console → Setup → **API access** → vincular a service account com
      papel **Release Manager**
- [ ] `base64 -i service-account.json | pbcopy` → secret
      `PLAY_SERVICE_ACCOUNT_BASE64`

## Fase 3 — Store listing (~1 h, pode ser em paralelo com a Fase 2)

- [ ] Ícone 512x512 PNG (baseado no `ic_launcher`)
- [ ] Feature graphic 1024x500
- [ ] 2+ screenshots de celular (rodar o app num emulador/dispositivo)
- [ ] Nome (30), descrição curta (80), descrição completa (4000)
- [ ] URL de política de privacidade — app 100% offline; hospedar página
      simples no GitHub Pages (o workflow `pages.yml` já publica o web build,
      criar `privacy-policy.md`/página e usar a URL)
- [ ] Preencher declaração de anúncios e permissões no console

## Fase 4 — Release

- [ ] Merge do PR `chore/application-id-limpo` na `main` (a branch
      `feature/CriacaoRulesetTerraform` já está merged via PR #3)
- [ ] Confirmar versão `1.0.0+1` no `pubspec.yaml` (ok)
- [ ] `git tag v1.0.0 && git push origin v1.0.0`
- [ ] Acompanhar run do `android-release.yml` (build → publish na faixa
      **internal**)

Aviso: a tag `v*` também dispara `release.yml` (web, GitHub Release) e
`ios-release.yml` (TestFlight). Se os secrets Apple ainda não existirem, o job
iOS vai falhar — isso não afeta o Android, mas sujará o histórico de Actions.
Se quiser evitar, adiar a tag iOS ou condicionar `if: secrets...` depois.

## Fase 5 — Pós-upload no Play Console

- [ ] Faixa interna → revisar release → avançar (teste fechado/aberto
      opcional, direto para produção se preferir)
- [ ] Preencher tudo que o console apontar como pendência (content rating,
      data privacy, público-alvo)
- [ ] Enviar para revisão (primeira revisão costuma levar ~1–7 dias)
- [ ] Ao publicar: verificar `versionCode` do próximo release (bump no
      `pubspec.yaml`, ex. `1.0.1+2`) e repetir Fase 4

## Critérios de conclusão

- AAB assinado com o keystore próprio (não debug) subido via CI
- App visível na faixa interna com o applicationId escolhido
- Listing completo e política de privacidade publicada
- Review enviada e aprovada
