# Parte 2 — Criar o app no Play Console e a service account

Pode ser feita em paralelo com a Parte 1. A taxa de developer já está paga.

## 1. Criar o app

1. Acesse https://play.google.com/console
2. **Criar app**:
   - Nome: **Controle Financeiro**
   - Idioma padrão: **pt-BR**
   - App ou jogo: **App**
   - Gratuito/pago: **Gratuito**
3. Confirmar a declaração de conformidade do Play

## 2. Criar a service account (upload automático via CI)

1. Abra https://console.cloud.google.com/iam-admin/serviceaccounts
2. Use o projeto do Google Cloud já vinculado à conta Play (ou crie um)
3. **Criar conta de serviço** — nome sugerido:
   `github-actions-play-upload`
4. Papel: pular na criação (o papel correto é atribuído no Play Console)
5. Abas da conta → **Chaves** → **Adicionar chave** → JSON → baixar o
   `service-account.json`

## 3. Vincular no Play Console

1. Play Console → **Configuração** → **Acesso à API**
2. A service account recém-criada aparece como pendente → **Vincular**
3. Atribuir o papel **Release Manager** (permite upload de releases)

A propagação pode levar alguns minutos.

## 4. Cadastrar o secret no GitHub

```bash
base64 -i service-account.json | pbcopy
```

Em https://github.com/cesarbotas/controle-financeiro-cbtech-app/settings/secrets/actions
→ secret `PLAY_SERVICE_ACCOUNT_BASE64` (cole o base64).

Apague o `service-account.json` do disco (ou guarde no cofre junto com o
keystore).

## Saída

- [ ] App criado no Play Console (nome, pt-BR, gratuito)
- [ ] Service account com chave JSON gerada
- [ ] Vinculada no Play Console com papel **Release Manager**
- [ ] Secret `PLAY_SERVICE_ACCOUNT_BASE64` cadastrado no GitHub
- [ ] JSON original apagado do disco ou guardado em cofre
