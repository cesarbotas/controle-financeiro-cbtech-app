# Guia Completo — Publicação na Google Play Store

Todos os passos em ordem. Só avance para o próximo quando o checklist
da etapa estiver completo.

**Status atual do projeto:**
- ✅ Keystore gerado (`/Users/cesarbotas/release.keystore`)
- ✅ ApplicationId definido (`com.cbtech.controlefinanceiro`)
- ✅ Workflow `android-release.yml` configurado
- ✅ Gradle atualizado para 9.3.1
- ⬜ Secrets cadastrados no GitHub (Etapa 1)
- ⬜ App configurado no Play Console (Etapa 2)
- ⬜ Service account vinculada (Etapa 3)
- ⬜ Store listing completo (Etapa 4)
- ⬜ Primeiro upload realizado (Etapa 5)

---

## ETAPA 1 — Cadastrar os secrets no GitHub

**Onde:** https://github.com/cesarbotas/controle-financeiro-cbtech-app/settings/secrets/actions

**Tempo estimado:** 10 minutos

### 1.1 — Copiar o base64 do keystore

Abra o Terminal e execute:

```bash
cat /Users/cesarbotas/keystore-backup/controle-financeiro-release.keystore.b64 | pbcopy
```

### 1.2 — Criar os secrets

Acesse o link acima. Para cada item abaixo:
- Clique em **"New repository secret"**
- Preencha o **Name** e o **Secret** exatamente como indicado
- Clique em **"Add secret"**

| # | Name | Secret |
|---|---|---|
| 1 | `ANDROID_KEYSTORE_BASE64` | cole o conteúdo copiado no passo 1.1 |
| 2 | `ANDROID_KEY_ALIAS` | `controle-financeiro` |
| 3 | `ANDROID_KEY_PASSWORD` | a senha que você digitou no keytool |
| 4 | `ANDROID_STORE_PASSWORD` | a mesma senha (você usou a mesma nos dois campos) |
| 5 | `PLAY_SERVICE_ACCOUNT_BASE64` | ⏳ preenchido na Etapa 3 |

### ✅ Checklist Etapa 1
- [ ] Secret `ANDROID_KEYSTORE_BASE64` criado
- [ ] Secret `ANDROID_KEY_ALIAS` criado
- [ ] Secret `ANDROID_KEY_PASSWORD` criado
- [ ] Secret `ANDROID_STORE_PASSWORD` criado

---

## ETAPA 2 — Criar e configurar o app no Play Console

**Onde:** https://play.google.com/console

**Tempo estimado:** 40 minutos

> O Play Console exige que você preencha várias seções antes de liberar
> o "Acesso à API" (necessário para o upload automático via CI).
> Faça todos os subitens abaixo sem pular nenhum.

### 2.1 — Criar o app

1. Faça login no Play Console com a conta Google que pagou a taxa
2. Clique em **"Criar app"** (botão azul, canto superior direito)
3. Preencha:
   - **Nome do app:** `Controle Financeiro`
   - **Idioma padrão:** Português (Brasil)
   - **App ou jogo:** App
   - **Gratuito ou pago:** Gratuito
4. Role até o final, marque as **duas caixas** de conformidade
5. Clique em **"Criar app"**

Você vai cair no painel do app com uma lista de pendências. Continue abaixo.

---

### 2.2 — Store listing (ficha da loja)

**Menu lateral:** Crescimento → Presença na loja → Ficha da loja principal

#### Textos

Cole os textos abaixo nos campos indicados:

**Nome do app** (30 caracteres):
```
Controle Financeiro
```

**Descrição curta** (80 caracteres):
```
Controle contas, despesas, receitas e cartões. 100% offline e seguro.
```

**Descrição completa** (4000 caracteres):
```
Organize suas finanças pessoais de forma simples, segura e completamente offline.

Recursos principais:
• Contas bancárias, poupança, carteira digital e dinheiro em espécie
• Lançamentos de receitas e despesas com categorias personalizadas
• Cartões de crédito com controle de limite, compras parceladas e faturas
• Resumo mensal com saldo, receitas, despesas e faturas em aberto
• Relatórios de gastos por categoria
• Transferências entre contas
• Backup e restauração protegidos por senha
• Desbloqueio por PIN e biometria (impressão digital / Face ID)

Privacidade em primeiro lugar:
Sem cadastro, sem internet, sem servidores. Todos os seus dados ficam
armazenados exclusivamente no seu dispositivo.

Desenvolvido por CBTech.
```

#### Ícone (512×512 px)

Execute no Terminal para gerar o ícone temporário:

```bash
sips -z 512 512 \
  ~/Git/controle-financeiro-cbtech-app/android/app/src/main/res/mipmap-xxxhdpi/ic_launcher.png \
  --out /tmp/icon-512.png && open /tmp/
```

Faça o upload do arquivo `/tmp/icon-512.png` no campo **"Ícone do app"**.

#### Feature graphic (1024×500 px) — obrigatório

Acesse https://www.canva.com (gratuito):
1. Clique em **"Criar design"** → **"Tamanho personalizado"**
2. Largura: `1024` / Altura: `500` → **"Criar novo design"**
3. Escolha uma cor de fundo (sugestão: `#0F766E`)
4. Adicione o texto **"Controle Financeiro"** centralizado em branco
5. Baixe em PNG e faça o upload no Play Console

#### Screenshots (mínimo 2)

Como capturar do app web:
1. Abra http://localhost:8321/ no Chrome
2. Pressione **F12** para abrir as DevTools
3. Clique no ícone de celular (**Toggle device toolbar**)
4. No seletor de dispositivos, escolha **Pixel 7** (ou similar)
5. Pressione **Ctrl+Shift+P**, digite `screenshot` e escolha
   **"Capture full size screenshot"**
6. Repita para pelo menos 2 telas diferentes (ex: Início e Transações)
7. Faça o upload das capturas no campo **"Capturas de tela do smartphone"**

#### Outros campos obrigatórios
- **Categoria:** Finanças
- **Tags:** finanças, controle financeiro, despesas, receitas, orçamento
- **E-mail de suporte:** seu e-mail (ex: cesarbotas@gmail.com)
- **Website:** pode deixar em branco ou colocar o GitHub Pages:
  `https://cesarbotas.github.io/controle-financeiro-cbtech-app/`

Clique em **"Salvar"** no topo da página.

---

### 2.3 — Política de privacidade

**Menu lateral:** Conteúdo do app → Política de privacidade

A política já está publicada pelo workflow do GitHub Pages. A URL é:
```
https://cesarbotas.github.io/controle-financeiro-cbtech-app/privacy-policy.html
```

> Se o Pages ainda não publicou (pode levar 2–5 min após o último push),
> verifique em: https://github.com/cesarbotas/controle-financeiro-cbtech-app/actions

1. Cole a URL no campo indicado
2. Clique em **"Salvar"**

---

### 2.4 — Classificação de conteúdo

**Menu lateral:** Conteúdo do app → Classificação de conteúdo

1. Clique em **"Iniciar questionário"**
2. Informe seu e-mail
3. **Categoria do app:** Utilitários / Produtividade
4. Nas perguntas seguintes, responda **"Não"** para todas
   (violência, conteúdo adulto, jogos de azar, etc.)
5. Clique em **"Calcular classificação"**
6. Clique em **"Aplicar classificação"**

---

### 2.5 — Público-alvo

**Menu lateral:** Conteúdo do app → Público-alvo e conteúdo

1. Faixa etária: marque **18 e mais**
   > Marcar 18+ elimina várias declarações extras obrigatórias
2. **O app atrai crianças involuntariamente?** → Não
3. Clique em **"Próximo"** → **"Salvar"**

---

### 2.6 — Segurança dos dados

**Menu lateral:** Conteúdo do app → Segurança dos dados

1. Clique em **"Começar"**
2. **O app coleta ou compartilha dados do usuário?** → **Não**
3. **O app usa criptografia?** → **Sim**
   - Tipo: criptografia padrão do Android / AES
4. **O app segue a política de Famílias?** → **Não**
5. Clique em **"Próximo"** em cada tela e ao final **"Salvar"**

---

### 2.7 — Anúncios

**Menu lateral:** Conteúdo do app → Anúncios

O app ainda **não tem anúncios** nesta versão. O AdMob será integrado
numa etapa futura (branch `feature/premium-admob`) com modelo freemium:
anúncios intersticiais removíveis com compra única de R$ 9,99.

Por enquanto selecione:
> **"Não, o app não contém anúncios"**

Clique em **"Salvar"**.

> ⚠️ Quando o AdMob for integrado, volte aqui e mude para
> **"Sim, o app contém anúncios"** e declare o tipo (intersticial)
> e a rede (AdMob). Ver
> [PARTE-2C-DECLARACOES-PLAY-CONSOLE.md](PARTE-2C-DECLARACOES-PLAY-CONSOLE.md).

---

### 2.8 — Acesso a dados (login Google)

**Menu lateral:** Conteúdo do app → Acesso a dados

O app usa o Google apenas para o backup opcional no Google Drive.
Não há login obrigatório.

1. Clique em **"Adicionar instruções de acesso"**
2. **O app requer login?** → **Não**
3. **Alguma funcionalidade requer login?** → **Sim**
   - Funcionalidade: **Backup no Google Drive**
   - Tipo de conta: **Google**
4. No campo de instruções de teste, escreva:
   ```
   O login com Google é opcional, usado só para backup no Drive.
   Para testar sem login: abra o app, crie um perfil local e use
   normalmente. Para testar o backup: Configurações → Backup →
   Enviar para o Google Drive.
   ```
5. Clique em **"Salvar"**

---

### 2.9 — Informações do app (contato)

**Menu lateral:** Conteúdo do app → Informações do app

Preencha:
- **E-mail:** seu e-mail
- Clique em **"Salvar"**

---

### ✅ Checklist Etapa 2
- [ ] App criado no Play Console
- [ ] Store listing preenchido (textos, ícone, feature graphic, screenshots)
- [ ] Política de privacidade cadastrada
- [ ] Classificação de conteúdo concluída
- [ ] Público-alvo definido (18+)
- [ ] Segurança dos dados preenchida (sem coleta)
- [ ] Anúncios declarados (sem anúncios na versão atual)
- [ ] Acesso a dados preenchido (login Google opcional para backup)
- [ ] Informações de contato preenchidas

> Para detalhes sobre as declarações de Anúncios e Login, consulte:
> [PARTE-2C-DECLARACOES-PLAY-CONSOLE.md](PARTE-2C-DECLARACOES-PLAY-CONSOLE.md)

---

## ETAPA 3 — Criar a service account e vincular no Play Console

**Tempo estimado:** 20 minutos

> Esta etapa só é possível **após completar a Etapa 2**. O Play Console
> bloqueia o "Acesso à API" enquanto as seções obrigatórias não estiverem
> preenchidas.

### 3.1 — Acessar o Google Cloud Console

**Onde:** https://console.cloud.google.com

1. Faça login com a **mesma conta Google** do Play Console
2. No seletor de projetos (topo da página, ao lado do logo):
   - Se aparecer um projeto já vinculado ao Play → selecione ele
   - Se não aparecer nenhum → clique em **"Novo Projeto"**:
     - Nome: `controle-financeiro-ci`
     - Clique em **"Criar"**
     - Aguarde 20 segundos e selecione o projeto criado

---

### 3.2 — Ativar a API do Google Play

1. No menu lateral (ícone ≡), clique em:
   **"APIs e serviços"** → **"Biblioteca"**
2. Na barra de busca, digite:
   ```
   Google Play Android Developer API
   ```
3. Clique no resultado que aparecer
4. Clique em **"Ativar"**
   > Se o botão mostrar "Gerenciar" em vez de "Ativar", a API já está
   > ativa — pode prosseguir

---

### 3.3 — Criar a service account

1. No menu lateral clique em:
   **"IAM e administrador"** → **"Contas de serviço"**
2. Clique em **"+ Criar conta de serviço"** (topo da página)
3. Preencha:
   - **Nome:** `github-actions-play`
   - **ID:** será preenchido automaticamente
   - **Descrição:** `Upload automático via GitHub Actions`
4. Clique em **"Criar e continuar"**
5. Na etapa **"Conceder acesso ao projeto"** — **não selecione nenhum papel**
   (o papel é atribuído no Play Console, não aqui)
6. Clique em **"Continuar"** e depois em **"Concluído"**

---

### 3.4 — Gerar a chave JSON

1. Na lista de contas de serviço, clique no e-mail da conta
   `github-actions-play@...` que acabou de criar
2. Clique na aba **"Chaves"**
3. Clique em **"Adicionar chave"** → **"Criar nova chave"**
4. Selecione **JSON** e clique em **"Criar"**
5. O arquivo `.json` é baixado automaticamente para o Mac
6. Renomeie para `play-service-account.json` e mova para local seguro

---

### 3.5 — Vincular no Play Console

**Onde:** https://play.google.com/console

1. No menu lateral, role até o final e clique em:
   **"Configuração"** → **"Acesso à API"**

   > ⚠️ Se esta opção ainda não aparecer ou mostrar pendências,
   > volte na Etapa 2 e confirme que todos os 8 itens do checklist
   > estão completos. O Play Console exige que o store listing,
   > política de privacidade, classificação, público-alvo, segurança
   > de dados e anúncios estejam todos preenchidos.

2. Você verá a seção **"Contas de serviço"**. A conta
   `github-actions-play` deve aparecer na lista.

   > Se não aparecer: clique em **"Saiba como criar contas de serviço"**
   > — esse link abre o Cloud Console **no projeto correto** vinculado
   > ao Play. Recrie a service account nesse projeto.

3. Na linha da sua service account, clique em **"Conceder acesso"**

4. Na tela de permissões, marque:
   - ✅ **Gerenciar versões de teste** (alpha, beta, internal)
   - ✅ **Gerenciar versões de produção**

5. Clique em **"Convidar usuário"** (ou **"Aplicar"** / **"Salvar"**
   conforme a versão do console)

6. Aguarde a mensagem de confirmação. A propagação leva até 5 minutos.

---

### 3.6 — Cadastrar o secret no GitHub

```bash
# Converte o JSON para base64 e copia para o clipboard
base64 -i ~/Downloads/play-service-account.json | pbcopy
```

1. Acesse:
   https://github.com/cesarbotas/controle-financeiro-cbtech-app/settings/secrets/actions
2. Clique em **"New repository secret"**
3. **Name:** `PLAY_SERVICE_ACCOUNT_BASE64`
4. **Secret:** cole (Cmd+V)
5. Clique em **"Add secret"**

Depois de cadastrado, apague o JSON do Mac:
```bash
rm ~/Downloads/play-service-account.json
```

### ✅ Checklist Etapa 3
- [ ] API do Google Play Android Developer ativada
- [ ] Service account `github-actions-play` criada
- [ ] Chave JSON gerada e baixada
- [ ] Service account vinculada no Play Console com permissão de upload
- [ ] Secret `PLAY_SERVICE_ACCOUNT_BASE64` cadastrado no GitHub
- [ ] JSON apagado do Mac

---

## ETAPA 4 — Primeiro release (tag v1.0.0)

**Tempo estimado:** 15 minutos + build do CI (~5 min)

> Execute apenas quando as Etapas 1, 2 e 3 estiverem com todos os
> checklists completos.

### 4.1 — Verificar a versão no pubspec.yaml

```bash
grep "^version" ~/Git/controle-financeiro-cbtech-app/pubspec.yaml
```

Deve mostrar `version: 1.0.0+1`. Se não estiver assim:

```bash
cd ~/Git/controle-financeiro-cbtech-app
sed -i '' 's/^version:.*/version: 1.0.0+1/' pubspec.yaml
git add pubspec.yaml
git commit -m "chore: versão 1.0.0+1 para o primeiro release"
git push
```

### 4.2 — Garantir que está na branch main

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

Acesse:
https://github.com/cesarbotas/controle-financeiro-cbtech-app/actions

Vai aparecer o workflow **"Android Release (Play Store)"** rodando.
Dois jobs:
- `Build & Sign AAB` — compila e assina (~3 min)
- `Publish to Play Store` — faz o upload (~1 min)

Se algum job falhar, veja a seção de erros no final deste guia.

### ✅ Checklist Etapa 4
- [ ] `pubspec.yaml` em `version: 1.0.0+1`
- [ ] Branch `main` atualizada
- [ ] Tag `v1.0.0` publicada
- [ ] Workflow `Build & Sign AAB` verde ✅
- [ ] Workflow `Publish to Play Store` verde ✅
- [ ] Release visível no Play Console → Testing → Internal testing

---

## ETAPA 5 — Da faixa interna para produção

**Tempo estimado:** 30 minutos + revisão do Google (1–7 dias)

### 5.1 — Testar na faixa interna

1. Play Console → **Testing → Internal testing**
2. Clique em **"Gerenciar testadores"**
3. Adicione seu e-mail como testador
4. Clique em **"Copiar link"** e abra no celular Android
5. Instale o app e valide:
   - Abre normalmente
   - PIN e biometria funcionam
   - Lançamentos salvam e aparecem
   - Ícone correto na tela inicial

### 5.2 — Preencher as notas de release

1. Play Console → Production → Clique no release `v1.0.0`
2. Campo **"O que há de novo nesta versão"** (pt-BR):
```
Versão inicial do Controle Financeiro.

• Contas bancárias e transferências
• Receitas e despesas com categorias
• Cartões de crédito com faturas e parcelamento
• Resumo mensal e relatórios
• Backup protegido por senha
• Tema claro e escuro
```

### 5.3 — Enviar para revisão

1. Play Console → Production → **"Criar release"**
2. Selecione o AAB `v1.0.0` já carregado
3. Adicione as notas de release (passo 5.2)
4. Clique em **"Revisar release"**
5. Clique em **"Começar a implementação para produção"**

A primeira revisão de conta nova leva de **1 a 7 dias úteis**.
O status aparece no Play Console → Overview.

### ✅ Checklist Etapa 5
- [ ] App testado na faixa interna no celular
- [ ] Notas de release escritas em pt-BR
- [ ] Release enviado para revisão de produção
- [ ] Aguardando aprovação do Google

---

## Erros comuns e soluções

| Erro no workflow | Causa | Solução |
|---|---|---|
| `Gradle version too low` | Gradle desatualizado | já corrigido para 9.3.1 |
| `Invalid keystore` | Base64 incorreto ou truncado | regerar: `base64 -i release.keystore \| pbcopy` e atualizar o secret |
| `Wrong password` | Senha errada no secret | conferir `ANDROID_KEY_PASSWORD` e `ANDROID_STORE_PASSWORD` |
| `Google Play API not enabled` | API não ativada no Cloud | Etapa 3.2 |
| `403 Permission denied` | Service account sem papel | Etapa 3.5 — verificar permissões |
| `Package not found` | App não criado no Play Console | Etapa 2.1 |
| `Version code already used` | versionCode repetido | aumentar o `+N` no `pubspec.yaml` |
| `Upload not found` | Secret `PLAY_SERVICE_ACCOUNT_BASE64` vazio | cadastrar o secret (Etapa 3.6) |

---

## Próximos releases (após o v1.0.0)

Para qualquer update futuro:

1. Atualize a versão no `pubspec.yaml` — o `+N` precisa sempre crescer:
   ```
   version: 1.0.1+2   ← próximo release
   version: 1.0.2+3   ← o seguinte
   ```
2. Faça commit e push na `main`
3. Crie a tag:
   ```bash
   git tag v1.0.1 && git push origin v1.0.1
   ```
4. O CI gera o AAB, assina e envia automaticamente para a faixa interna
5. No Play Console, promova para produção quando quiser

A revisão dos updates subsequentes costuma levar horas, não dias.
