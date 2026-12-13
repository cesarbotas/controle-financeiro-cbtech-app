# Publicação na Google Play Store — Passo a passo

## 👉 Use o guia consolidado

O guia completo com todos os passos em ordem, sem precisar navegar
entre arquivos:

**[GUIA-COMPLETO-PLAY-STORE.md](GUIA-COMPLETO-PLAY-STORE.md)**

Ele cobre, em sequência:
1. Cadastrar os secrets no GitHub (keystore)
2. Criar e configurar o app no Play Console
3. Criar a service account e vincular no Play Console
4. Primeiro release via tag v1.0.0
5. Da faixa interna para produção

---

## Documentos individuais (referência)

Caso precise consultar uma parte isolada:

| Parte | Documento | Conteúdo |
|---|---|---|
| 0 | [PARTE-0-APPLICATION-ID.md](PARTE-0-APPLICATION-ID.md) | ApplicationId definido |
| 1 | [PARTE-1-KEYSTORE-SECRETS.md](PARTE-1-KEYSTORE-SECRETS.md) | Keystore e secrets |
| 2 | [PARTE-2-PLAY-CONSOLE.md](PARTE-2-PLAY-CONSOLE.md) | Criar app e service account |
| 2B | [PARTE-2B-CONFIGURACAO-MINIMA-PLAY.md](PARTE-2B-CONFIGURACAO-MINIMA-PLAY.md) | Configuração mínima para liberar Acesso à API |
| 2C | [PARTE-2C-DECLARACOES-PLAY-CONSOLE.md](PARTE-2C-DECLARACOES-PLAY-CONSOLE.md) | Declarações: Anúncios, Login Google e Segurança dos dados |
| 3 | [PARTE-3-STORE-LISTING.md](PARTE-3-STORE-LISTING.md) | Store listing |
| 4 | [PARTE-4-RELEASE.md](PARTE-4-RELEASE.md) | Release via tag |
| 5 | [PARTE-5-POS-UPLOAD.md](PARTE-5-POS-UPLOAD.md) | Pós-upload e produção |

---

## Branches

| Branch | Finalidade |
|---|---|
| `feature/SubidaNaPlayStore` | Configuração da loja e publicação |
| `feature/premium-admob` | Conta premium (R$ 9,99) + AdMob intersticial |

O modelo freemium (anúncios removíveis com compra única) será desenvolvido
na branch `feature/premium-admob`. Quando pronto, as declarações de Anúncios
no Play Console precisarão ser atualizadas conforme a PARTE-2C.

---

## Links úteis

- Play Console: https://play.google.com/console
- Google Cloud Console: https://console.cloud.google.com
- Google Cloud IAM: https://console.cloud.google.com/iam-admin/serviceaccounts
- Secrets do repo: https://github.com/cesarbotas/controle-financeiro-cbtech-app/settings/secrets/actions
- Política de privacidade: https://cesarbotas.github.io/controle-financeiro-cbtech-app/privacy-policy.html
