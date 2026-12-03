# Arquitetura e Modelo de Dados

## Visão geral

```
main.dart
  └─ ProviderScope
       └─ MaterialApp.router (tema claro/escuro persistido)
            └─ GoRouter
                 ├─ telas de autenticação (welcome, perfil, PIN, login)
                 └─ StatefulShellRoute (MainShell — barra inferior)
                      ├─ /dashboard    Início
                      ├─ /transactions Transações
                      ├─ /credit-cards Cartões
                      ├─ /reports      Relatórios
                      └─ /settings     Config
                 └─ rotas empilhadas (context.push): formulários, detalhes, backup
```

## Camadas por feature

Cada feature segue a mesma divisão:

```
features/<feature>/
  domain/
    entities/        # modelos puros de negócio
    repositories/    # interfaces (contratos)
  data/
    repositories/    # implementações sobre o Drift
  application/      # Riverpod: notifiers, providers e estados
  presentation/     # telas (screens)
```

A UI nunca fala com o banco direto: usa os notifiers (application), que usam
as interfaces de repositório (domain) implementadas pela camada data. Isso
permite trocar o Drift por uma API futura sem tocar nas telas.

## Providers centrais

| Provider | Papel |
|---|---|
| `databaseProvider` | Instância única do `AppDatabase` |
| `authNotifierProvider` | Perfil, PIN e status de sessão |
| `accountsNotifierProvider` | Contas e transferências |
| `transactionsNotifierProvider` | Lançamentos e filtros |
| `creditCardsNotifierProvider` | Cartões, compras e faturas |
| `cardPurchasesProvider` | Compras de um cartão (FutureProvider.family) |
| `openInvoicesProvider` | Faturas em aberto de todos os cartões |
| `selectedMonthProvider` | Mês escolhido (Início, Transações, Relatórios) |
| `themeModeProvider` | Tema claro/escuro/sistema persistido |

## Banco de dados (schema v4)

Tabelas e relacionamentos (chaves por `id` texto UUID):

- `user_profiles` — perfil único com hash do PIN e flag de biometria
- `accounts` — contas com `initial_balance`/`current_balance` em centavos
- `transfers` — transferências entre contas (ajusta os dois saldos)
- `categories` / `subcategories` — categorias por usuário
- `transactions` — lançamentos (income/expense, pending/paid, fixa/variável,
  parcela n/total); quando paga, movimenta o saldo da conta
- `credit_cards` — cartões com limite, dia de fechamento/vencimento e a conta
  de débito da fatura
- `credit_card_purchases` — compras no cartão (valor total + nº de parcelas)
- `invoices` — fatura por cartão/mês, com total, pago e status
- `purchase_installments` — parcela de uma compra vinculada à fatura
- `invoice_payments` — pagamentos de fatura (debitam a conta)

## Regras de negócio essenciais

- **Dinheiro sempre em centavos** (`int`), formatado só na exibição.
- Compra no cartão **não** cria transação de despesa; o dinheiro sai da conta
  apenas no pagamento da fatura.
- Limite disponível = limite − soma das parcelas pendentes das faturas não pagas.
- Fatura é criada automaticamente no mês competente da parcela; se a compra
  ocorre após o fechamento, empurra para o mês seguinte.
- Excluir compra só é permitido se nenhuma parcela foi paga (dinheiro já saiu).
- Excluir cartão remove em cascata compras, parcelas, faturas e pagamentos.
- Mês selecionado é global: o resumo do Início, os filtros de Transações e os
  Relatórios usam o mesmo provider.

## Multiplataforma do banco

`lib/core/database/connection/` usa conditional import:

- `dart.library.io` → `connection_native.dart` (SQLite por FFI + isolate)
- `dart.library.js_interop` → `connection_web.dart` (sql.js + IndexedDB,
  com `sql-wasm.js` servido a partir de `web/`)

## Segurança

- PIN guardado como hash (SHA-256 + salt) via `flutter_secure_storage`.
- Biometria opcional (`local_auth`), sempre com fallback para PIN.
- Backup exportado com criptografia e checksum (SHA-256).
