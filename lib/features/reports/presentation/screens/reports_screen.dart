import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:controle_financeiro/core/utils/currency_formatter.dart';
import 'package:controle_financeiro/core/utils/category_icons.dart';
import 'package:controle_financeiro/core/utils/month_provider.dart';
import 'package:controle_financeiro/features/transactions/application/transactions_providers.dart';
import 'package:controle_financeiro/features/categories/domain/entities/category.dart';
import 'package:controle_financeiro/features/credit_cards/application/credit_cards_providers.dart';

class ReportsScreen extends ConsumerWidget {
  const ReportsScreen({super.key});

  static const routeName = '/reports';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final txState = ref.watch(transactionsNotifierProvider);
    final categories = ref.watch(categoriesNotifierProvider);
    final cardState = ref.watch(creditCardsNotifierProvider);

    final now = ref.watch(selectedMonthProvider);
    final monthlyTxs = txState.transactions.where((t) =>
        t.competenceDate.month == now.month &&
        t.competenceDate.year == now.year).toList();

    // Group expenses by category
    final Map<String, int> expensesByCategory = {};
    for (final tx in monthlyTxs.where((t) => t.type == TransactionType.expense)) {
      expensesByCategory[tx.categoryId] = (expensesByCategory[tx.categoryId] ?? 0) + tx.amount;
    }

    final totalExpense = monthlyTxs
        .where((t) => t.type == TransactionType.expense)
        .fold(0, (sum, t) => sum + t.amount);
    final totalIncome = monthlyTxs
        .where((t) => t.type == TransactionType.income)
        .fold(0, (sum, t) => sum + t.amount);
    final result = totalIncome - totalExpense;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Relatórios e Indicadores'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20.0),
        children: [
          Card(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                IconButton(
                  icon: const Icon(Icons.chevron_left),
                  onPressed: () => ref
                      .read(selectedMonthProvider.notifier)
                      .previousMonth(),
                ),
                Expanded(
                  child: Text(
                    monthLabel(now),
                    textAlign: TextAlign.center,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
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
          ),
          const SizedBox(height: 16),
          Card(
            color: theme.colorScheme.surfaceContainerHighest,
            child: Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Balanço Mensal (${_getMonthName(now.month)}/${now.year})',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Receitas Realizadas:'),
                      Text(
                        CurrencyFormatter.format(totalIncome),
                        style: TextStyle(color: Colors.green.shade700, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Despesas Realizadas:'),
                      Text(
                        CurrencyFormatter.format(totalExpense),
                        style: TextStyle(color: Colors.red.shade700, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                  const Divider(height: 24),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Resultado do Mês:', style: TextStyle(fontWeight: FontWeight.bold)),
                      Text(
                        CurrencyFormatter.format(result),
                        style: TextStyle(
                          color: result >= 0 ? Colors.green.shade700 : Colors.red.shade700,
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          Text(
            'Gastos por Categoria',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          if (expensesByCategory.isEmpty)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Center(
                  child: Text(
                    'Nenhuma despesa paga neste mês.',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
              ),
            )
          else
            ...expensesByCategory.entries.map((entry) {
              final cat = categories.firstWhere(
                (c) => c.id == entry.key,
                orElse: () => Category(
                  id: '',
                  userId: '',
                  name: 'Outros',
                  type: TransactionType.expense,
                  createdAt: DateTime.now(),
                ),
              );
              final catIcon = CategoryIcon.forCategory(cat.name);
              final percentage = totalExpense > 0 ? (entry.value / totalExpense) : 0.0;

              return Card(
                margin: const EdgeInsets.only(bottom: 8),
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          CircleAvatar(
                            radius: 16,
                            backgroundColor: catIcon.color.withValues(alpha: 0.15),
                            child: Icon(catIcon.icon, color: catIcon.color, size: 18),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(cat.name,
                                style: const TextStyle(
                                    fontWeight: FontWeight.bold)),
                          ),
                          Text(CurrencyFormatter.format(entry.value),
                              style: const TextStyle(
                                  fontWeight: FontWeight.bold)),
                        ],
                      ),
                      const SizedBox(height: 8),
                      LinearProgressIndicator(
                        value: percentage,
                        backgroundColor: Colors.grey.shade200,
                        color: theme.colorScheme.primary,
                        minHeight: 6,
                        borderRadius: BorderRadius.circular(3),
                      ),
                    ],
                  ),
                ),
              );
            }),
          const SizedBox(height: 24),
          Text(
            'Uso dos Cartões de Crédito',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          ...cardState.cards.map((card) {
            final used = card.limitAmount - card.availableLimit;
            return Card(
              margin: const EdgeInsets.only(bottom: 8),
              child: ListTile(
                title: Text(card.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                subtitle: Text('Disponível: ${CurrencyFormatter.format(card.availableLimit)}'),
                trailing: Text(
                  'Usado: ${CurrencyFormatter.format(used)}',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
            );
          }),
        ],
      ),
    );
  }

  String _getMonthName(int month) {
    const months = [
      'Janeiro', 'Fevereiro', 'Março', 'Abril', 'Maio', 'Junho',
      'Julho', 'Agosto', 'Setembro', 'Outubro', 'Novembro', 'Dezembro'
    ];
    return months[month - 1];
  }
}
