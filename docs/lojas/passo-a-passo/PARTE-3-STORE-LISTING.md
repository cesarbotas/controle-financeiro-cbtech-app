# Parte 3 — Store listing (dados da página na loja)

Depende do app já criado (Parte 2). É o conteúdo que o usuário vê na loja e
a revisão do Google exige completo.

## 1. Ativos visuais

| Item | Especificação | Como produzir |
|---|---|---|
| Ícone | 512x512, PNG 32-bit | exportar do logo (base: `ic_launcher`) |
| Feature graphic | 1024x500, PNG/JPG | banner promocional |
| Screenshots | 2+ de celular, 16:9 ou 9:16 | rodar o app num emulador e capturar |

Sugestão de telas para screenshot: dashboard/lista de contas, lançamento
novo, relatório/gráfico.

## 2. Textos

- **Nome do app** (30 caracteres): `Controle Financeiro` (18) ✓
- **Descrição curta** (80): uma frase, ex.:
  "Controle suas contas, despesas e receitas de forma simples e offline."
- **Descrição completa** (4000): o que o app faz, recursos (offline,
  categorias, relatórios), sem promessas exageradas.

## 3. Política de privacidade (URL obrigatória)

O app é 100% offline e não coleta dados — mas o Google exige a URL. Opção
mais rápida: página no GitHub Pages.

1. Criar `docs/privacy-policy.md` (ou HTML) no repo, com: coleta de dados
   (nenhuma), permissões usadas, contato
2. O workflow `pages.yml` publica o build web; a política pode ficar em
   `https://cesarbotas.github.io/controle-financeiro-cbtech-app/privacy-policy.html`
   (ajustar caminho ao que for publicado)
3. Cadastrar a URL no Play Console → App content → Privacy policy

## 4. Preencher no Play Console

Cada item em **Grow → Store presence → Store listing** e **App content**:

- [ ] Store listing completo (textos, ícone, feature graphic, screenshots)
- [ ] Política de privacidade (URL)
- [ ] App category (Finanças)
- [ ] Detalhes de contato
- [ ] Declaração de anúncios (o app não tem anúncios)
- [ ] Content rating (questionário — app financeiro, público geral)
- [ ] Público-alvo (18+ simplifica declarações)
- [ ] Data safety (sem coleta de dados)
- [ ] País de distribuição (Brasil; ou mundial, tanto faz para app offline)

## Saída

- [ ] Ícone 512, feature graphic e screenshots prontos e enviados
- [ ] Textos publicados
- [ ] Política de privacidade no ar e cadastrada
- [ ] Todos os cardes "pendências" do App content resolvidos
