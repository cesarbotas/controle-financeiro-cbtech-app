import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:controle_financeiro/features/authentication/application/auth_notifier.dart';
import 'package:controle_financeiro/features/accounts/application/accounts_providers.dart';
import 'package:controle_financeiro/features/accounts/domain/entities/account.dart';
import 'package:controle_financeiro/features/transactions/application/transactions_providers.dart';
import 'package:controle_financeiro/features/transactions/domain/entities/transaction_entity.dart';
import 'package:controle_financeiro/features/categories/domain/entities/category.dart' show TransactionType;
import 'package:controle_financeiro/features/credit_cards/application/credit_cards_providers.dart';
import 'package:controle_financeiro/core/utils/currency_formatter.dart';
import 'package:controle_financeiro/core/utils/month_provider.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  static const routeName = '/dashboard';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final profile = ref.watch(authNotifierProvider).profile;
    final accountsState = ref.watch(accountsNotifierProvider);
    final txState = ref.watch(transactionsNotifierProvider);
    final month = ref.watch(selectedMonthProvider);
    final openInvoices = ref.watch(openInvoicesProvider);

    // Resumo do mês escolhido
    final monthTxs = txState.transactions.where((t) =>
        t.competenceDate.year == month.year &&
        t.competenceDate.month == month.month);
    final income = monthTxs
        .where((t) =>
            t.type == TransactionType.income &&
            t.status == TransactionStatus.paid)
        .fold(0, (sum, t) => sum + t.amount);
    final expense = monthTxs
        .where((t) =>
            t.type == TransactionType.expense &&
            t.status == TransactionStatus.paid)
        .fold(0, (sum, t) => sum + t.amount);
    final openInvoicesTotal = openInvoices.maybeWhen(
      data: (invoices) => invoices.fold(
          0, (sum, inv) => sum + (inv.totalAmount - inv.paidAmount)),
      orElse: () => 0,
    );
    final finalBalance = income - expense - openInvoicesTotal;

    return Scaffold(
      appBar: AppBar(
        title: Text('Olá, ${profile?.name ?? 'Usuário'}'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Card resumo do mês
              Card(
                elevation: 3,
                child: Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          IconButton(
                            icon: const Icon(Icons.chevron_left),
                            onPressed: () => ref
                                .read(selectedMonthProvider.notifier)
                                .previousMonth(),
                          ),
                          Text(
                            monthLabel(month),
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          IconButton(
                            icon: const Icon(Icons.chevron_right),
                            onPressed: () => ref
                                .read(selectedMonthProvider.notifier)
                                .nextMonth(),
                          ),
                        ],
                      ),
                      const Divider(height: 24),
                      _summaryRow(
                        context,
                        'Receitas',
                        CurrencyFormatter.format(income),
                        Icons.arrow_downward,
                        Colors.green,
                      ),
                      _summaryRow(
                        context,
                        'Despesas',
                        CurrencyFormatter.format(expense),
                        Icons.arrow_upward,
                        Colors.red,
                      ),
                      _summaryRow(
                        context,
                        'Faturas em Aberto (CC)',
                        CurrencyFormatter.format(openInvoicesTotal),
                        Icons.credit_card,
                        Colors.orange,
                      ),
                      const Divider(height: 24),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Saldo Final do Mês',
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            CurrencyFormatter.format(finalBalance),
                            style: theme.textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: finalBalance >= 0
                                  ? Colors.green.shade700
                                  : Colors.red.shade700,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              // Contas de bancos
              Card(
                child: ListTile(
                  leading: Icon(
                    Icons.account_balance,
                    color: theme.colorScheme.primary,
                  ),
                  title: const Text('Contas de Bancos'),
                  subtitle: Text(
                    '${accountsState.accounts.where((a) => a.status == AccountStatus.active).length} conta(s) • Saldo: ${CurrencyFormatter.format(accountsState.totalBalance)}',
                  ),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => context.push('/accounts'),
                ),
              ),
              const SizedBox(height: 20),
              // Ações principais (destacadas)
              Row(
                children: [
                  Expanded(
                    flex: 3,
                    child: _bigAction(
                      context,
                      icon: Icons.arrow_circle_up,
                      label: 'Nova Despesa',
                      onTap: () => context.push(
                        '/transactions/form',
                        extra: TransactionType.expense,
                      ),
                      background: Colors.red.shade50,
                      iconColor: Colors.red.shade700,
                      border: Colors.red.shade200,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    flex: 3,
                    child: _bigAction(
                      context,
                      icon: Icons.arrow_circle_down,
                      label: 'Nova Receita',
                      onTap: () => context.push(
                        '/transactions/form',
                        extra: TransactionType.income,
                      ),
                      background: Colors.green.shade50,
                      iconColor: Colors.green.shade700,
                      border: Colors.green.shade200,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _bigAction(
                      context,
                      icon: Icons.account_balance,
                      label: 'Nova Conta',
                      onTap: () => context.push('/accounts/form'),
                      background: theme.colorScheme.primaryContainer
                          .withValues(alpha: 0.5),
                      iconColor: theme.colorScheme.primary,
                      border: theme.colorScheme.primaryContainer,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: _bigAction(
                      context,
                      icon: Icons.add_shopping_cart,
                      label: 'Compra CC',
                      onTap: () => context.push('/credit-cards/purchase'),
                      background: Colors.orange.shade50,
                      iconColor: Colors.orange.shade700,
                      border: Colors.orange.shade200,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _bigAction(
                      context,
                      icon: Icons.credit_card,
                      label: 'Novo Cartão',
                      onTap: () => context.push('/credit-cards/form'),
                      background: theme.colorScheme.secondaryContainer
                          .withValues(alpha: 0.5),
                      iconColor: theme.colorScheme.secondary,
                      border: theme.colorScheme.secondaryContainer,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Botão de ação grande e destacado, com ícone em círculo colorido.
  Widget _bigAction(
    BuildContext context, {
    required IconData icon,
    required String label,
    required VoidCallback onTap,
    required Color background,
    required Color iconColor,
    required Color border,
  }) {
    final theme = Theme.of(context);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 20.0, horizontal: 12.0),
        decoration: BoxDecoration(
          color: background,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: border),
        ),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: iconColor.withValues(alpha: 0.15),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: iconColor, size: 32),
            ),
            const SizedBox(height: 10),
            Text(
              label,
              textAlign: TextAlign.center,
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _summaryRow(
    BuildContext context,
    String label,
    String value,
    IconData icon,
    Color color,
  ) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6.0),
      child: Row(
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              label,
              style: theme.textTheme.bodyLarge,
            ),
          ),
          Text(
            value,
            style: theme.textTheme.bodyLarge?.copyWith(
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}
