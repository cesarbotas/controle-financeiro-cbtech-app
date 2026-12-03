# Processo de Release

## Versionamento

`MAJOR.MINOR.PATCH` no `pubspec.yaml` (campo `version`, ex.: `1.0.0+1`).
O número após `+` é o `versionCode` (Android) / `CFBundleVersion` (iOS) e
**precisa subir a cada release**.

## Checklist de release

1. [ ] Atualizar `version` no `pubspec.yaml` (ex.: `1.0.1+2`)
2. [ ] `flutter test` verde localmente
3. [ ] `flutter analyze` sem erros
4. [ ] PR para `main` com os checks verdes
5. [ ] Criar a tag: `git tag v1.0.1 && git push origin v1.0.1`
6. [ ] Acompanhar os workflows de Android e iOS na aba Actions
7. [ ] Conferir o bundle na faixa interna do Play / no TestFlight
8. [ ] Preencher as notas de release no console da loja
9. [ ] Promover para produção

## O que cada tag dispara

- `release.yml` → GitHub Release com o build web (.zip)
- `android-release.yml` → AAB assinado + upload na faixa interna do Play
- `ios-release.yml` → IPA + upload para TestFlight

## Rollback

- Play Console: "desfazer" a faixa ou parar o rollout (o AAB permanece)
- TestFlight: desativar o build
- Web: o deploy do Pages reflete a `main`; reverter via revert-commit

## Notas

- Android exige `versionCode` crescente; o Flutter usa o build number
  do `pubspec.yaml`, então nunca reutilize o `+N`
- Assinatura Android é única por keystore: **perder o keystore impede
  atualizar o app** (e o Play não permite trocar de chave, exceto com o
  programa de reset de key). Guarde backup seguro
- A primeira subida para o Play Console exige o cadastro do app (nome,
  descrição, icones, prints) e a revisão do Google
