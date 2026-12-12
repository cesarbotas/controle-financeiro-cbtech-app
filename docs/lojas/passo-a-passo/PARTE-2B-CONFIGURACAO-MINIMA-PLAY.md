# Parte 2B — Configuração mínima para liberar o Acesso à API

O Play Console exige que certas seções do app estejam preenchidas antes de
liberar a área de "Configuração → Acesso à API". Faça os passos abaixo em
ordem — são os mínimos necessários para desbloquear.

---

## Onde fica tudo

No menu lateral esquerdo do Play Console, dentro do seu app, você vai ver:

```
▼ Crescimento
    Store listing
▼ Conteúdo do app
    Classificação de conteúdo
    Público-alvo
    Segurança dos dados
    Anúncios
    Política de privacidade
▼ Lançamento
    Testes internos
```

---

## Passo 1 — Store Listing (dados básicos da loja)

**Menu:** Crescimento → Presença na loja → Ficha da loja principal

Preencha o mínimo:

1. **Nome do app:** `Controle Financeiro`
2. **Descrição curta** (até 80 caracteres):
   ```
   Controle contas, despesas, receitas e cartões. 100% offline e seguro.
   ```
3. **Descrição completa** (até 4000 caracteres):
   ```
   Organize suas finanças pessoais de forma simples, segura e completamente offline.

   Recursos:
   • Contas bancárias, poupança, carteira digital e dinheiro em espécie
   • Lançamentos de receitas e despesas com categorias
   • Cartões de crédito com controle de limite, compras e faturas
   • Resumo mensal com saldo, receitas e despesas
   • Relatórios de gastos por categoria
   • Backup e restauração protegidos por senha
   • Desbloqueio por PIN e biometria
   • Sem cadastro, sem internet, sem servidores — seus dados ficam só no seu dispositivo

   Desenvolvido por CBTech.
   ```
4. **Ícone do app:** PNG 512×512 — use qualquer ícone temporário por enquanto
   (pode ser o ícone padrão do Flutter exportado em 512px).
   Para exportar o ícone padrão do Flutter em 512px, rode:
   ```bash
   # No Mac, copie um dos ícones existentes e redimensione
   sips -z 512 512 \
     ~/Git/controle-financeiro-cbtech-app/android/app/src/main/res/mipmap-xxxhdpi/ic_launcher.png \
     --out /tmp/icon-512.png
   ```
   Faça o upload do `/tmp/icon-512.png`.

5. **Feature graphic** (1024×500): obrigatório para publicação, mas
   pode ser uma imagem simples por enquanto. Crie um fundo colorido
   com o nome do app no Canva (canva.com) em segundos — gratuito.

6. **Screenshots:** no mínimo 2 capturas de tela do app rodando.
   Como capturar no Chrome (versão web):
   - Abra http://localhost:8321/
   - F12 → ícone de celular (Toggle device toolbar) → escolha Pixel 5
   - Tire a captura com Ctrl+Shift+P → "Capture screenshot"
   - Repita para 2 telas diferentes (ex: Início e Transações)

7. **Categoria:** Finanças

8. **E-mail de contato:** seu e-mail

9. Clique em **"Salvar"** no topo.

---

## Passo 2 — Política de Privacidade

**Menu:** Conteúdo do app → Política de privacidade

O Google exige uma URL. Como o app não coleta nenhum dado, crie
uma página simples:

1. Crie o arquivo abaixo no projeto:

```bash
cat > ~/Git/controle-financeiro-cbtech-app/web/privacy-policy.html << 'EOF'
<!DOCTYPE html>
<html lang="pt-BR">
<head><meta charset="UTF-8"><title>Política de Privacidade — Controle Financeiro</title></head>
<body style="font-family:sans-serif;max-width:600px;margin:40px auto;padding:0 20px">
<h1>Política de Privacidade</h1>
<p><strong>Última atualização:</strong> Dezembro de 2024</p>
<h2>Coleta de dados</h2>
<p>O aplicativo <strong>Controle Financeiro</strong> <strong>não coleta, transmite
ou armazena nenhum dado pessoal em servidores externos</strong>.
Todos os dados (contas, transações, configurações) ficam armazenados
exclusivamente no dispositivo do usuário.</p>
<h2>Permissões</h2>
<p>O app pode solicitar permissão de biometria (impressão digital ou Face ID)
exclusivamente para desbloquear o acesso local. Nenhuma informação biométrica
é armazenada pelo app.</p>
<h2>Backup</h2>
<p>A funcionalidade de backup exporta os dados em formato criptografado
protegido por senha definida pelo próprio usuário. O destino do backup
(dispositivo, nuvem pessoal) é escolhido pelo usuário.</p>
<h2>Contato</h2>
<p>Dúvidas: cesarbotas@gmail.com</p>
</body>
</html>
EOF
```

2. Faça commit e push — o workflow de Pages vai publicar automaticamente:

```bash
cd ~/Git/controle-financeiro-cbtech-app
git add web/privacy-policy.html
git commit -m "docs: política de privacidade para Play Store"
git push
```

3. A URL ficará em:
   ```
   https://cesarbotas.github.io/controle-financeiro-cbtech-app/privacy-policy.html
   ```
   (pode levar 2–3 minutos para o Pages publicar após o push)

4. No Play Console → Conteúdo do app → Política de privacidade:
   cole a URL acima e clique em **"Salvar"**.

---

## Passo 3 — Classificação de Conteúdo

**Menu:** Conteúdo do app → Classificação de conteúdo

1. Clique em **"Iniciar questionário"**
2. Categoria: **Utilitários**
3. Responda **Não** para todas as perguntas (violência, conteúdo adulto etc.)
4. Clique em **"Calcular classificação"** → **"Aplicar classificação"**

---

## Passo 4 — Público-alvo

**Menu:** Conteúdo do app → Público-alvo

1. Faixa etária: marque **18 e mais**
   (isso elimina várias declarações extras obrigatórias)
2. O app atrai crianças? **Não**
3. Clique em **"Próximo"** → **"Salvar"**

---

## Passo 5 — Segurança dos dados

**Menu:** Conteúdo do app → Segurança dos dados

1. Clique em **"Iniciar"**
2. **O app coleta ou compartilha dados com terceiros?** → **Não**
3. **O app usa criptografia?** → **Sim** (o backup usa SHA-256)
4. **O app segue a política de Famílias do Google Play?** → **Não**
5. Clique em **"Salvar"**

---

## Passo 6 — Anúncios

**Menu:** Conteúdo do app → Anúncios

Selecione **"Não, o app não contém anúncios"** → **"Salvar"**.

---

## Passo 7 — Verificar se desbloqueou

Após preencher os 6 passos acima:

1. No menu lateral, role até **Configuração** (parte de baixo)
2. Clique em **Acesso à API**
3. Se a tela aparecer com a lista de service accounts, está desbloqueado ✅
4. Se ainda mostrar pendências, clique no link de pendências — ele vai
   indicar exatamente qual seção falta preencher

---

## Checklist

- [ ] Store listing preenchido (nome, descrições, ícone, screenshots)
- [ ] Política de privacidade publicada no GitHub Pages e URL cadastrada
- [ ] Classificação de conteúdo concluída
- [ ] Público-alvo definido (18+)
- [ ] Segurança dos dados preenchida (sem coleta)
- [ ] Anúncios declarados (sem anúncios)
- [ ] Acesso à API desbloqueado → service account vinculada
