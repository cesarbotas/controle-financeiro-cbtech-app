# Publicação iOS — Apple App Store

## Situação atual

| Item | Estado |
|---|---|
| Conta Apple Developer (US$ 99/ano) | **Pendente de contratação** |
| Xcode na máquina local | **Não instalado** (só Command Line Tools) |
| Pipeline `.github/workflows/ios-release.yml` | Pronto, aguardando secrets |
| `ios/ExportOptions.plist` | Pronto (ajustar TEAMID) |

Enquanto isso, builds iOS não podem ser gerados nem localmente (Xcode
ausente) nem em CI (precisa dos certificados da conta paga).

## Passo a passo quando a conta estiver ativa

1. **Xcode local**: instalar da App Store e
   `sudo xcode-select --switch /Applications/Xcode.app/Contents/Developer`
2. **App ID**: developer.apple.com → Certificates, Identifiers & Profiles →
   registrar o bundle ID (o atual é o padrão do Flutter; se quiser trocar,
   troque antes do primeiro upload)
3. **Certificado Apple Distribution**: criar, exportar .p12 (com senha)
4. **Provisioning profile** de App Store para o bundle ID
5. **Chave de API do App Store Connect** (Users and Access → Integrations):
   salve o .p8, o Key ID e o Issuer ID
6. **Registrar o app** no App Store Connect (nome, bundle ID, SKU)
7. **Secrets no GitHub**:

   - `IOS_P12_BASE64` — `base64 -i cert.p12`
   - `IOS_P12_PASSWORD`
   - `IOS_MOBILEPROVISION_BASE64`
   - `ASC_KEY_BASE64`, `ASC_KEY_ID`, `ASC_ISSUER_ID`

8. Ajustar `TEAMID` no `ios/ExportOptions.plist`
9. `git tag v1.0.0 && git push origin v1.0.0` → upload para o TestFlight

## Store listing iOS

- Ícone 1024x1024 sem transparência
- Screenshots das telas exigidas (6.9" e 6.5" no mínimo)
- Descrição, palavras-chave (100 chars), suporte e política de privacidade
- A revisão da Apple costuma levar 24-48h

## Notas técnicas

- Runner do workflow: `macos-15` com Xcode 16 (a action seleciona)
- O build usa `flutter build ipa --release` com export manual
  (certificado Distribution + profile de App Store)
- Upload via `xcrun altool --upload-app` com a chave do App Store Connect
- TestFlight primeiro; App Store formal depois de testes
