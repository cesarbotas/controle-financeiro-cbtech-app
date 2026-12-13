# Guia Completo — Publicação na Google Play Store

Documento único, em ordem. Só avance quando o checklist da etapa estiver completo.

**Status atual:**
- ✅ Keystore gerado
- ✅ ApplicationId definido (`com.cbtech.controlefinanceiro`)
- ✅ Workflows CI configurados (Flutter 3.41.4)
- ✅ App criado no Play Console
- ✅ Ficha da loja preenchida (textos)
- ✅ Declarações preenchidas (PIN, anúncios, segurança)
- ⬜ Secrets cadastrados no GitHub (Etapa 1)
- ⬜ Ícone + Feature Graphic + Screenshots enviados (Etapa 2)
- ⬜ Service account criada e vinculada (Etapa 3)
- ⬜ Primeiro AAB enviado via CI (Etapa 4)
- ⬜ Teste fechado com 12 testadores por 14 dias (Etapa 5)
- ⬜ Acesso de produção solicitado (Etapa 6)

---

## ETAPA 1 — Cadastrar os secrets no GitHub

**Onde:** https://github.com/cesarbotas/controle-financeiro-cbtech-app/settings/secrets/actions

**Tempo:** 10 minutos

### 1.1 — Copiar o base64 do keystore

```bash
cat /Users/cesarbotas/keystore-backup/controle-financeiro-release.keystore.b64 | pbcopy
```

### 1.2 — Criar os 4 secrets

Para cada linha abaixo: clique em **"New repository secret"**, preencha e clique em **"Add secret"**.

| Secret | Valor |
|---|---|
| `ANDROID_KEYSTORE_BASE64` | cole o conteúdo copiado no passo 1.1 |
| `ANDROID_KEY_ALIAS` | `controle-financeiro` |
| `ANDROID_KEY_PASSWORD` | a senha que você digitou no keytool |
| `ANDROID_STORE_PASSWORD` | a mesma senha |

O 5º secret (`PLAY_SERVICE_ACCOUNT_BASE64`) é cadastrado na Etapa 3.

### ✅ Checklist Etapa 1
- [ ] `ANDROID_KEYSTORE_BASE64` criado
- [ ] `ANDROID_KEY_ALIAS` criado
- [ ] `ANDROID_KEY_PASSWORD` criado
- [ ] `ANDROID_STORE_PASSWORD` criado

---

## ETAPA 2 — Visuais da loja (ícone, feature graphic, screenshots)

**Onde:** Play Console → Presença na loja → Ficha da loja principal → aba Recursos

**Tempo:** 20 minutos

### 2.1 — Ícone 512×512 px

Execute no Terminal:

```bash
sips -z 512 512 \
  ~/Git/controle-financeiro-cbtech-app/android/app/src/main/res/mipmap-xxxhdpi/ic_launcher.png \
  --out /tmp/icon-512.png
open /tmp/
```

Faça upload do `/tmp/icon-512.png` no campo **Ícone do aplicativo**.

### 2.2 — Feature graphic 1024×500 px

1. Acesse https://www.canva.com → **Criar design** → **Tamanho personalizado**
2. Largura `1024` / Altura `500` → **Criar novo design**
3. Fundo cor `#0F766E`
4. Texto centralizado branco grande: `Controle Financeiro`
5. Texto menor abaixo: `Organize suas finanças. 100% offline.`
6. Baixar como **PNG** e fazer upload no campo **Recurso gráfico**

### 2.3 — Screenshots (mínimo 2, ideal 4)

**No Chrome com o app rodando em http://localhost:8321/:**

1. Pressione **Cmd+Option+I** para abrir o DevTools
2. Clique no ícone de celular (Toggle device toolbar)
3. No seletor de dispositivo escolha **Pixel 7** (ou Galaxy S20 Ultra)
4. Para cada tela, pressione **Cmd+Shift+P** → digite `screenshot` → **"Capture screenshot"**
5. Os arquivos vão para a pasta **Downloads**

**Telas a capturar:**

| # | Tela | Como chegar |
|---|---|---|
| 1 | Início com resumo do mês | Tela inicial após login |
| 2 | Transações com lista | Aba Transações |
| 3 | Cartões | Aba Cartões |
| 4 | Relatórios | Aba Relatórios |

**Verificar tamanho mínimo (1080px):**

```bash
sips -g pixelWidth -g pixelHeight ~/Downloads/screenshot*.png
```

Se for menor que 1080px, redimensione:

```bash
# Para cada arquivo, ajuste o nome conforme necessário
sips -z 2340 1080 ~/Downloads/screenshot-01-inicio.png \
  --out ~/Downloads/screenshot-01-inicio-ok.png
```

Faça upload das capturas no campo **Capturas de tela do telefone**.

### ✅ Checklist Etapa 2
- [ ] Ícone 512×512 enviado
- [ ] Feature graphic 1024×500 enviado
- [ ] Mínimo 2 screenshots enviadas
- [ ] Ficha da loja salva (botão Salvar no topo)

---

## ETAPA 3 — Service account (upload automático via CI)

**Tempo:** 20 minutos

> ⚠️ Esta etapa requer que a Etapa 2 esteja completa. O Play Console
> só libera **Configuração → Acesso à API** depois que a ficha da
> loja e todas as declarações estiverem preenchidas e salvas.

### 3.1 — Acessar o Google Cloud Console

**Onde:** https://console.cloud.google.com

1. Faça login com a **mesma conta Google** do Play Console
2. No seletor de projetos (topo):
   - Se aparecer um projeto vinculado ao Play → selecione ele
   - Se não → clique em **"Novo Projeto"** → nome `controle-financeiro-ci` → **"Criar"**

### 3.2 — Ativar a API do Google Play

1. Menu ≡ → **"APIs e serviços"** → **"Biblioteca"**
2. Busque: `Google Play Android Developer API`
3. Clique no resultado → **"Ativar"**
   (se mostrar "Gerenciar", já está ativa — pode prosseguir)

### 3.3 — Criar a service account

1. Menu ≡ → **"IAM e administrador"** → **"Contas de serviço"**
2. Clique em **"+ Criar conta de serviço"**
3. Preencha:
   - **Nome:** `github-actions-play`
   - **Descrição:** `Upload automático via GitHub Actions`
4. Clique em **"Criar e continuar"**
5. Na etapa de papel → **não selecione nenhum** → clique em **"Continuar"** → **"Concluído"**

### 3.4 — Gerar a chave JSON

1. Na lista, clique no e-mail da conta `github-actions-play@...`
2. Aba **"Chaves"** → **"Adicionar chave"** → **"Criar nova chave"**
3. Selecione **JSON** → **"Criar"**
4. O arquivo `.json` baixa automaticamente

### 3.5 — Vincular no Play Console

**Onde:** https://play.google.com/console

1. Menu lateral → **"Configuração"** → **"Acesso à API"**

   > Se a opção não aparecer: volte e confirme que a Etapa 2 está
   > completa com todos os itens salvos.
   >
   > Se aparecer mensagem de projeto não vinculado: clique no link
   > **"Ir para o Google Cloud Console"** dentro do Play Console —
   > isso abre o projeto **correto**. Recrie a service account
   > **nesse** projeto (não em outro) e volte aqui.

2. Encontre `github-actions-play` na lista → clique em **"Conceder acesso"**
3. Marque:
   - ✅ Gerenciar versões de teste
   - ✅ Gerenciar versões de produção
4. Clique em **"Convidar usuário"** / **"Salvar"**
5. Aguarde até 5 minutos para propagar

### 3.6 — Cadastrar o secret no GitHub

```bash
base64 -i ~/Downloads/play-service-account.json | pbcopy
```

Acesse https://github.com/cesarbotas/controle-financeiro-cbtech-app/settings/secrets/actions
→ **"New repository secret"**
→ Nome: `PLAY_SERVICE_ACCOUNT_BASE64`
→ Cole (Cmd+V) → **"Add secret"**

Depois apague o JSON do Mac:

```bash
rm ~/Downloads/play-service-account.json
```

### ✅ Checklist Etapa 3
- [ ] API do Google Play Android Developer ativada
- [ ] Service account `github-actions-play` criada
- [ ] Chave JSON gerada
- [ ] Service account vinculada no Play Console
- [ ] Secret `PLAY_SERVICE_ACCOUNT_BASE64` cadastrado
- [ ] JSON apagado do Mac

---

## ETAPA 4 — Primeiro upload via CI (tag v1.0.0)

**Tempo:** 15 minutos + ~5 min de build

> Execute somente quando as Etapas 1, 2 e 3 estiverem completas.

### 4.1 — Verificar versão

```bash
grep "^version" ~/Git/controle-financeiro-cbtech-app/pubspec.yaml
# Deve mostrar: version: 1.0.0+1
```

### 4.2 — Garantir que está na main com tudo atualizado

```bash
cd ~/Git/controle-financeiro-cbtech-app
git checkout main && git pull
```

### 4.3 — Criar e publicar a tag

```bash
git tag v1.0.0
git push origin v1.0.0
```

### 4.4 — Acompanhar o workflow

Acesse: https://github.com/cesarbotas/controle-financeiro-cbtech-app/actions

Aguarde o workflow **"Android Release (Play Store)"** — dois jobs:
- `Build & Sign AAB` (~3 min)
- `Publish to Play Store` (~1 min)

Quando ficar verde ✅, o AAB aparece em:
Play Console → **Testing → Internal testing**

### ✅ Checklist Etapa 4
- [ ] Tag `v1.0.0` publicada
- [ ] Workflow `Build & Sign AAB` verde
- [ ] Workflow `Publish to Play Store` verde
- [ ] Release visível no Play Console → Internal testing

---

## ETAPA 5 — Teste fechado (obrigatório para produção)

**Tempo:** mínimo 14 dias corridos

> O Google exige teste fechado com **pelo menos 12 testadores** por
> **pelo menos 14 dias** antes de liberar o acesso à produção.
> Este é o maior gargalo de tempo do processo.

### 5.1 — Criar o teste fechado

1. Play Console → **Testing → Closed testing** → **"Criar faixa"**
2. Nome da faixa: `alpha`
3. Clique em **"Criar"**

### 5.2 — Adicionar o AAB ao teste fechado

1. Clique em **"Criar nova versão"**
2. Selecione o AAB `v1.0.0` já carregado (ou faça upload manual)
3. Preencha as notas de release:
   ```
   Versão inicial — Controle Financeiro CBTech
   • Contas, receitas, despesas e cartões de crédito
   • Relatórios mensais
   • Backup protegido por senha
   • Tema claro e escuro
   ```
4. Clique em **"Salvar"** → **"Revisar versão"** → **"Iniciar implementação"**

### 5.3 — Adicionar 12 testadores

1. Na faixa alpha → aba **"Testadores"**
2. Clique em **"Criar lista de e-mails"**
3. Nome da lista: `testadores-alpha`
4. Adicione os e-mails dos 12 testadores (podem ser conhecidos, família, amigos)
   - Precisam ter conta Google
   - Precisam aceitar o convite pelo link opt-in
5. Clique em **"Salvar alterações"**
6. Copie o **link de opt-in** e envie para os 12 testadores

> 💡 Dica: Use o seu próprio e-mail + e-mails de pessoas próximas.
> Os testadores só precisam aceitar o convite — não precisam usar o app.
> Mas é melhor se usarem para coletar feedback real.

### 5.4 — Aguardar 14 dias

O Play Console mostra o contador:
- **"X testador(es) está(ão) participando no momento"**
- **"Testando há X dias"**

Ambos precisam atingir os critérios antes de solicitar produção.

### ✅ Checklist Etapa 5
- [ ] Faixa alpha criada
- [ ] AAB `v1.0.0` publicado na faixa alpha
- [ ] Lista de e-mails criada com 12+ testadores
- [ ] Link opt-in enviado para todos
- [ ] 12+ testadores aceitaram o convite (aparecem como "participando")
- [ ] 14 dias de teste concluídos

---

## ETAPA 6 — Solicitar acesso de produção

**Tempo:** 30 minutos + revisão do Google (1–7 dias)

> Só disponível após a Etapa 5 completa (12 testadores, 14 dias).

### 6.1 — Verificar pré-requisitos no painel

Play Console → **Painel** → seção **"Produção"**

Todos os itens devem aparecer com ✅ verde:
- Publicar uma versão de teste fechado ✅
- Pelo menos 12 testadores ✅
- Teste fechado por 14 dias ✅

### 6.2 — Criar o release de produção

1. Play Console → **Production** → **"Criar release"**
2. Selecione o AAB `v1.0.0`
3. Notas de release (pt-BR):
   ```
   Versão inicial do Controle Financeiro.

   • Contas bancárias, poupança e carteiras
   • Receitas e despesas com categorias
   • Cartões de crédito com faturas e parcelamento
   • Resumo mensal e relatórios de gastos
   • Backup criptografado por senha
   • Tema claro e escuro
   • 100% offline — seus dados ficam só no seu dispositivo
   ```
4. Clique em **"Revisar release"**

### 6.3 — Responder o questionário de produção

O Play Console vai fazer perguntas sobre o teste fechado:
- Quantos usuários testaram? → `12` (ou mais)
- Por quantos dias? → `14` (ou mais)
- Recebeu feedback? → Descreva brevemente
- Corrigiu problemas encontrados? → Sim / Não

### 6.4 — Enviar para revisão

Clique em **"Começar a implementação para produção"**.

A primeira revisão leva de **1 a 7 dias úteis**.
Acompanhe em Play Console → **Overview** (vai mostrar "Em análise").

### ✅ Checklist Etapa 6
- [ ] 3 pré-requisitos de produção verdes no painel
- [ ] Release de produção criado com notas em pt-BR
- [ ] Questionário de produção respondido
- [ ] Enviado para revisão
- [ ] Aprovado pelo Google ✅

---

## Erros comuns e soluções

| Erro | Causa | Solução |
|---|---|---|
| `Gradle version too low` | Gradle desatualizado | já corrigido para 9.3.1 |
| `Invalid keystore` | Base64 incorreto | regenerar: `base64 -i release.keystore \| pbcopy` |
| `Wrong password` | Senha errada no secret | conferir `ANDROID_KEY_PASSWORD` |
| `Google Play API not enabled` | API não ativada | Etapa 3.2 |
| `403 Permission denied` | Service account sem papel | Etapa 3.5 |
| `Package not found` | App não criado no Play Console | Etapa 2 |
| `Version code already used` | versionCode repetido | aumentar `+N` no pubspec.yaml |
| Acesso à API não aparece | Ficha da loja incompleta | completar Etapa 2 e salvar tudo |
| Menos de 12 testadores | Link opt-in não aceito | reenviar link, confirmar aceite |

---

## Próximos releases após v1.0.0

```bash
# 1. Atualizar versão — o +N SEMPRE precisa crescer
# pubspec.yaml: version: 1.0.1+2

# 2. Commit e push na main
git add pubspec.yaml && git commit -m "chore: versão 1.0.1+2" && git push

# 3. Tag
git tag v1.0.1 && git push origin v1.0.1

# 4. CI gera e envia para faixa interna automaticamente
# 5. Play Console → promover para produção quando pronto
```

A revisão de updates subsequentes costuma levar horas, não dias.

---

## Modelo freemium (próxima fase)

Após a publicação do v1.0.0, o modelo de anúncios com remoção por
compra única (R$ 9,99) será desenvolvido na branch `feature/premium-admob`.

Consulte: [docs/lojas/PREMIUM-ADMOB.md](../PREMIUM-ADMOB.md)
