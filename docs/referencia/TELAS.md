# Mapa de Telas e Navegação

## Abas (barra inferior — `MainShell`)

| Aba | Rota | Tela | Conteúdo |
|---|---|---|---|
| Início | `/dashboard` | `DashboardScreen` | Resumo do mês, contas, ações rápidas |
| Transações | `/transactions` | `TransactionsScreen` | Filtro de mês, agrupamento por dia, saldo |
| Cartões | `/credit-cards` | `CreditCardsScreen` | Lista de cartões com bandeira e limite |
| Relatórios | `/reports` | `ReportsScreen` | Balanço, gastos por categoria, uso dos cartões |
| Config | `/settings` | `SettingsScreen` | Tema, biometria, backup, bloqueio, reset |

## Telas empilhadas (abrem por cima, com botão voltar)

| Rota | Tela | Entrada |
|---|---|---|
| `/accounts` | `AccountsScreen` | lista de contas |
| `/accounts/form` | `AccountFormScreen` | `extra: Account?` (edição) |
| `/accounts/detail` | `AccountDetailScreen` | `extra: Account` |
| `/accounts/transfer` | `TransferScreen` | transferência entre contas |
| `/transactions/form` | `TransactionFormScreen` | `extra: TransactionType` (receita/despesa) |
| `/transactions/detail` | `TransactionDetailScreen` | `extra: TransactionEntity` |
| `/credit-cards/form` | `CreditCardFormScreen` | novo cartão (combo de bandeira) |
| `/credit-cards/detail` | `CreditCardDetailScreen` | `extra: CreditCard` — compras + faturas + excluir |
| `/credit-cards/purchase` | `CreditCardPurchaseFormScreen` | `extra: CreditCard?` (pré-seleção) |
| `/credit-cards/pay-invoice` | `InvoicePaymentScreen` | `extra: Invoice` |
| `/backup` | `BackupScreen` | exportar/restaurar |

## Autenticação (fora do shell)

| Rota | Tela |
|---|---|
| `/welcome` | `WelcomeScreen` |
| `/create-profile` | `CreateProfileScreen` |
| `/setup-pin` | `SetupPinScreen` |
| `/login` | `LoginScreen` (PIN/biometria) |

O `redirect` do GoRouter governa o fluxo: sem perfil → welcome; sem PIN →
setup; bloqueado → login; autenticado → dashboard.

## Elementos por tela

- **Início**: seletor de mês global, card Resumo (Receitas, Despesas,
  Faturas em Aberto CC, Saldo Final), card Contas de Bancos, botões grandes
  (Nova Despesa, Nova Receita, Nova Conta, Compra CC, Novo Cartão)
- **Transações**: seletor de mês, filtro (tipo/conta/categoria), lista por
  dia com saldo do dia, rodapé com receitas/despesas/saldo do mês
- **Cartões**: combo de bandeiras, progresso de limite, detalhe com compras
  (com excluir) e faturas (com pagar)
- **Config**: tema claro/escuro/auto persistido, biometria, backup,
  bloqueio, reset de dados
