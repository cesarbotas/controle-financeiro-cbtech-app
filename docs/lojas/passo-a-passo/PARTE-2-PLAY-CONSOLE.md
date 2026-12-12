# Parte 2 — Criar o app no Play Console e a Service Account

---

## Bloco A — Criar o app no Play Console

**Site:** https://play.google.com/console

1. Faça login com a conta Google que pagou a taxa de developer.

2. Na tela inicial clique no botão azul **"Criar app"** (canto superior direito).

3. Preencha o formulário:
   - **Nome do app:** `Controle Financeiro`
   - **Idioma padrão:** Português (Brasil)
   - **App ou jogo:** App
   - **Gratuito ou pago:** Gratuito

4. Role até o final, marque as **duas caixas** de declaração de conformidade
   (políticas do Play e diretrizes de exportação dos EUA).

5. Clique em **"Criar app"**.

   Você cai no painel do app. Na barra lateral esquerda vai aparecer
   uma lista de pendências — ignore por enquanto.

---

## Bloco B — Criar a Service Account no Google Cloud

A service account é a credencial que o GitHub Actions usa para fazer o upload
automático do AAB sem precisar da sua senha.

### B1 — Abrir o Google Cloud Console

**Site:** https://console.cloud.google.com

1. No seletor de projetos (topo da página, ao lado do logo Google Cloud),
   clique e escolha o projeto que aparece vinculado à sua conta do Play.
   - Se não aparecer nenhum projeto, clique em **"Novo Projeto"**, dê o nome
     `controle-financeiro-ci` e clique em **"Criar"**.
   - Aguarde 10–20 segundos e selecione o projeto criado.

### B2 — Ativar a API do Google Play Android Developer

1. No menu lateral (ícone ≡), clique em **"APIs e serviços"** →
   **"Biblioteca"**.
2. Na caixa de busca, digite `Google Play Android Developer API`.
3. Clique no resultado e depois em **"Ativar"**.
   - Se já estiver ativo, o botão vai mostrar "Gerenciar" — tudo certo,
     pode pular.

### B3 — Criar a service account

1. No menu lateral clique em **"IAM e administrador"** →
   **"Contas de serviço"**.

2. Clique em **"+ Criar conta de serviço"** (topo da página).

3. Preencha:
   - **Nome da conta de serviço:** `github-actions-play`
   - **ID da conta de serviço:** preenchido automaticamente (pode deixar)
   - **Descrição:** `Upload automático via GitHub Actions`

4. Clique em **"Criar e continuar"**.

5. Na etapa **"Conceder acesso"** — **não selecione nenhum papel aqui**.
   O papel correto é atribuído dentro do Play Console (próximo bloco).
   Clique em **"Continuar"** e depois em **"Concluído"**.

### B4 — Gerar a chave JSON

1. Na lista de contas de serviço, clique no e-mail da conta
   `github-actions-play@...` que acabou de criar.

2. Clique na aba **"Chaves"**.

3. Clique em **"Adicionar chave"** → **"Criar nova chave"**.

4. Selecione **JSON** e clique em **"Criar"**.

5. O arquivo `*.json` é baixado automaticamente para o Mac.
   Renomeie para `play-service-account.json` e guarde em local seguro
   (junto com o keystore). **Não commite no git.**

---

## Bloco C — Vincular a service account no Play Console

> ⚠️ **Pré-requisito:** o Play Console só libera a tela de "Acesso à API"
> depois que o app tiver store listing, política de privacidade, classificação
> de conteúdo, público-alvo, segurança de dados e anúncios preenchidos.
> Se a opção não aparecer, siga primeiro a
> **[PARTE-2B — Configuração mínima](PARTE-2B-CONFIGURACAO-MINIMA-PLAY.md)**
> e depois volte aqui.
>
> Para o passo a passo completo e em ordem, consulte o
> **[Guia Completo](GUIA-COMPLETO-PLAY-STORE.md)** (Etapa 3.5).

**Site:** https://play.google.com/console

1. No menu lateral esquerdo, role até o final e clique em
   **"Configuração"** → **"Acesso à API"**.

2. Você verá a seção **"Contas de serviço"**. A conta que acabou de criar
   no Google Cloud vai aparecer aqui (pode levar 1–2 minutos para propagar).

   > Se não aparecer, clique em **"Saiba como criar contas de serviço"** —
   > isso abre o Google Cloud Console no projeto correto. Crie a conta de
   > serviço **nesse projeto** (não em outro) e volte ao Play Console.

3. Na linha da sua service account, clique em **"Conceder acesso"**.

4. Na tela de permissões, role até **"Versões"** e marque:
   - ✅ **Gerenciar versões de produção**
   - ✅ **Gerenciar versões de teste** (alpha, beta, internal)
   
   Ou selecione o papel pré-definido **"Gerente de versões"** se aparecer
   como opção na parte superior da tela.

5. Clique em **"Convidar usuário"** (o botão pode variar — pode ser
   "Aplicar" ou "Salvar").

6. Aguarde a mensagem de confirmação. A propagação pode levar até 5 minutos.

---

## Bloco D — Cadastrar o secret no GitHub

De volta ao terminal do Mac:

```bash
# Converte o JSON para base64 e copia para o clipboard
base64 -i ~/Downloads/play-service-account.json | pbcopy
```

1. Acesse:
   https://github.com/cesarbotas/controle-financeiro-cbtech-app/settings/secrets/actions

2. Clique em **"New repository secret"**.

3. Nome: `PLAY_SERVICE_ACCOUNT_BASE64`

4. Valor: Cole (Cmd+V) — é o base64 que acabou de copiar.

5. Clique em **"Add secret"**.

Depois de cadastrado, apague o JSON do Mac (ou guarde no cofre junto com
o keystore):

```bash
rm ~/Downloads/play-service-account.json
```

---

## Checklist de saída

- [ ] App criado no Play Console (nome "Controle Financeiro", pt-BR, gratuito)
- [ ] API do Google Play Android Developer ativada no Cloud
- [ ] Service account `github-actions-play` criada no Cloud
- [ ] Chave JSON gerada e baixada
- [ ] Service account vinculada no Play Console com permissão de upload
- [ ] Secret `PLAY_SERVICE_ACCOUNT_BASE64` cadastrado no GitHub
- [ ] JSON original apagado do Mac ou guardado em cofre

---

## Problemas comuns

**"A conta de serviço não aparece no Play Console"**
→ A service account precisa ser criada no projeto Google Cloud que está
vinculado ao Play Console. No Play Console → Configuração → Acesso à API,
tem um link direto "Ir para o Google Cloud Console" — use esse link para
garantir que está no projeto certo.

**"Permissão negada no upload"**
→ O papel atribuído no Play Console não deu permissão de upload. Volte em
Configuração → Acesso à API, encontre a service account e edite as permissões
adicionando "Gerenciar versões de teste" e "Gerenciar versões de produção".

**"Key does not exist" no workflow**
→ O secret `PLAY_SERVICE_ACCOUNT_BASE64` está vazio ou com conteúdo
incorreto. Regere o base64 e atualize o secret.
