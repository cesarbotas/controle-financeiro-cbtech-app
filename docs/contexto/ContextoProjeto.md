# Contexto do Projeto — Controle Financeiro CBTech

## Visão geral

Aplicativo de organização financeira pessoal multiplataforma (Android, iOS e
Web). Todos os dados ficam no dispositivo (SQLite via Drift), com camada de
segurança local (PIN + biometria) e backup criptografado. Não existe backend:
o projeto é 100% offline-first, e a arquitetura de repositórios deixa a porta
aberta para uma API futura.

## Objetivos do produto

1. **Contas**: múltiplas contas bancárias, poupança, carteira digital e outras.
2. **Receitas e despesas**: lançamentos com categoria, subcategoria, despesa
   fixa/variável, competência, vencimento e status pago/pendente.
3. **Cartões de crédito**: múltiplos cartões, limite, fechamento, vencimento,
   compras com parcelamento e faturas geradas automaticamente.
4. **Dashboard e relatórios**: resumo do mês (receitas, despesas, faturas em
   aberto, saldo final), gastos por categoria e uso dos cartões.
5. **Segurança**: PIN local, biometria opcional, backup com hash.

## Roadmap original (fases)

1. Fundação e autenticação local — **concluída**
2. Contas financeiras — **concluída**
3. Receitas e despesas (filtros, parcelamentos) — **concluída**
4. Cartões de crédito (compras, faturas, limite) — **concluída**
5. Dashboard e relatórios — **concluída**

## Estado atual (posição de dezembro)

- Navegação por barra inferior: Início | Transações | Cartões | Relatórios | Config
- Temas claro/escuro persistidos e ícones por categoria
- Publicação web via GitHub Pages a cada merge na main
- Rulesets do repositório gerenciados por Terraform
- Pipelines de loja (Play Store / App Store) preparados, aguardando secrets
  (Play Store paga; Apple Developer pendente)

## Próximos passos

1. Configurar secrets do Android e publicar na faixa interna do Play
2. Criar app na Play Console e submeter para revisão
3. Contratar Apple Developer, gerar certificados e habilitar pipeline iOS
4. Evoluções de produto: evolução mensal, próximos vencimentos, orçamentos

## Decisões técnicas relevantes

| Decisão | Motivo |
|---|---|
| Drift + SQLite | Dados locais com tipagem e migrations |
| Riverpod (StateNotifier) | Estado reativo desacoplado das telas |
| go_router + StatefulShellRoute | Menu inferior com estado por aba |
| Valores em centavos (int) | Evitar erros de ponto flutuante em dinheiro |
| conditional import no banco | Mesmo código roda nativo (FFI) e web (sql.js) |
| Terraform para rulesets | Proteção de branch como código, revisada em PR |
