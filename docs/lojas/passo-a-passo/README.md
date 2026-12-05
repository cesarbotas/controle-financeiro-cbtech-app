# Publicação na Play Store — Passo a passo

Guia dividido em partes, na ordem em que devem ser executadas. Cada parte
termina com um checklist de saída; só avance quando ele estiver completo.

| Parte | Documento | Pré-requisito | Tempo |
|---|---|---|---|
| 0 | [applicationId](PARTE-0-APPLICATION-ID.md) | nenhum | 10 min |
| 1 | [Keystore e secrets](PARTE-1-KEYSTORE-SECRETS.md) | Parte 0 merged | 15 min |
| 2 | [Play Console e service account](PARTE-2-PLAY-CONSOLE.md) | nenhum (paralela) | 30 min |
| 3 | [Store listing](PARTE-3-STORE-LISTING.md) | app criado (Parte 2) | 1 h |
| 4 | [Release v1.0.0](PARTE-4-RELEASE.md) | Partes 1–3 completas | 15 min |
| 5 | [Pós-upload e produção](PARTE-5-POS-UPLOAD.md) | AAB na faixa interna | 30 min + revisão |

Visão geral: [`../PLANO_PLAY_STORE.md`](../PLANO_PLAY_STORE.md).

URLs úteis:

- Play Console: https://play.google.com/console
- Google Cloud IAM: https://console.cloud.google.com/iam-admin/serviceaccounts
- Secrets do repo: https://github.com/cesarbotas/controle-financeiro-cbtech-app/settings/secrets/actions
