# Parte 4 — Release v1.0.0 (tag e CI)

Só execute quando as Partes 1–3 estiverem completas. Sob o AAB assinado na
faixa **interna** do Play Console.

## Antes de tagear

- [ ] PR da Parte 0 merged na `main`
- [ ] 5 secrets presentes no GitHub
- [ ] App criado no Play Console (o upload falha se o app não existir)
- [ ] `pubspec.yaml` em `version: 1.0.0+1` (já está)

## Executar

```bash
git checkout main && git pull
git tag v1.0.0
git push origin v1.0.0
```

A tag `v*` dispara três workflows:

| Workflow | O que faz | Observação |
|---|---|---|
| `android-release.yml` | AAB → Play Store (faixa interna) | o que interessa |
| `release.yml` | build web → GitHub Release | roda normal |
| `ios-release.yml` | TestFlight | **falha** se os secrets Apple não existirem; não impacta o Android |

Acompanhe em
https://github.com/cesarbotas/controle-financeiro-cbtech-app/actions.
O job `publish` só passa se a service account e o pacote
`com.cbtech.controlefinanceiro` estiverem corretos.

## Se o job falhar

- `Google Play API is not enabled`: ligar a Google Play Android Developer API
  no projeto Cloud vinculado
- `403 ... not linked`: service account sem papel Release Manager
- `Package name not found`: o app no console foi criado com outro package —
  checar Parte 2
- Assinatura: os 4 secrets Android estão errados/incompletos

## Após o sucesso

No Play Console → **Testing → Internal testing** deve aparecer o release
`v1.0.0 (1)`. Siga para a Parte 5.

## Saída

- [ ] Run do `android-release.yml` verde (jobs `build` e `publish`)
- [ ] Release visível na faixa interna com `versionCode 1`
