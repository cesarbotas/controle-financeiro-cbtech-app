# Parte 0 — Definir o applicationId (pré-requisito de tudo)

O ID do app no Google é definitivo: **não pode ser trocado depois do primeiro
upload**. Foi decidido usar o ID limpo `com.cbtech.controlefinanceiro`.

## O que foi feito

PR `chore/application-id-limpo` com:

1. `namespace` e `applicationId` em `android/app/build.gradle.kts` →
   `com.cbtech.controlefinanceiro`
2. `MainActivity.kt` movido para
   `android/app/src/main/kotlin/com/cbtech/controlefinanceiro/` (package
   atualizado)
3. `packageName` em `.github/workflows/android-release.yml` →
   `com.cbtech.controlefinanceiro`
4. Build validado: `flutter build appbundle --debug` passou

## Passos

1. Abrir o PR:
   https://github.com/cesarbotas/controle-financeiro-cbtech-app/pull/new/chore/application-id-limpo
2. Revisar o diff (5 arquivos) e merge na `main`

## Saída

- [x] PR aberto
- [ ] Merged na `main`
- [ ] `grep applicationId android/app/build.gradle.kts` mostra
      `com.cbtech.controlefinanceiro` na `main`
