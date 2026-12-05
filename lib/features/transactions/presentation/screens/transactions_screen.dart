import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:controle_financeiro/core/utils/currency_formatter.dart';
import 'package:controle_financeiro/core/utils/category_icons.dart';
import 'package:controle_financeiro/core/utils/month_provider.dart';
import 'package:controle_financeiro/features/transactions/application/transactions_providers.dart';
import 'package:controle_financeiro/features/transactions/domain/entities/transaction_entity.dart';
import 'package:controle_financeiro/features/categories/domain/entities/category.dart';
import 'package:controle_financeiro/features/accounts/application/accounts_providers.dart';
import 'package:controle_financeiro/features/accounts/domain/entities/account.dart';

class TransactionsScreen extends ConsumerStatefulWidget {
  const TransactionsScreen({super.key});

  static const routeName = '/transactions';

  @override
  ConsumerState<TransactionsScreen> createState() =>
      _TransactionsScreenState();
}

class _TransactionsScreenState extends ConsumerState<TransactionsScreen> {
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final month = ref.watch(selectedMonthProvider);
    final txState = ref.watch(transactionsNotifierProvider);
    final categories = ref.watch(categoriesNotifierProvider);
    final accounts =
        ref.watch(accountsNotifierProvider).accounts;

    // Filtro do mês escolhido + filtros do estado
    final filtered = txState.filteredTransactions
        .where((tx) =>
            tx.competenceDate.year == month.year &&
            tx.competenceDate.month == month.month)
        .toList()
      ..sort((a, b) => b.competenceDate.compareTo(a.competenceDate));

    // Agrupar por dia
    final byDay = <DateTime, List<TransactionEntity>>{};
    for (final tx in filtered) {
      final day = DateTime(tx.competenceDate.year, tx.competenceDate.month,
          tx.competenceDate.day);
      byDay.putIfAbsent(day, () => []).add(tx);
    }
    final days = byDay.keys.toList()..sort((a, b) => b.compareTo(a));

    // Totais do mês
    final monthIncome = filtered
        .where((t) => t.type == TransactionType.income)
        .fold(0, (sum, t) => sum + t.amount);
    final monthExpense = filtered
        .where((t) => t.type == TransactionType.expense)
        .fold(0, (sum, t) => sum + t.amount);
    final monthBalance = monthIncome - monthExpense;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Transações'),
        actions: [
          IconButton(
            icon: const Icon(Icons.filter_list),
            onPressed: () => _showFilterBottomSheet(context, ref),
            tooltip: 'Filtrar',
          ),
        ],
      ),
      body: Column(
        children: [
          // Seletor de mês
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
            child: Card(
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
                      monthLabel(month),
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
          ),
          // Lista agrupada por dia
          Expanded(
            child: txState.isLoading
                ? const Center(child: CircularProgressIndicator())
                : RefreshIndicator(
                    onRefresh: () async {
                      await ref
                          .read(transactionsNotifierProvider.notifier)
                          .loadTransactions();
                    },
                    child: filtered.isEmpty
                        ? ListView(
                            children: [
                              const SizedBox(height: 80),
                              Padding(
                                padding: const EdgeInsets.all(32.0),
                                child: Text(
                                  'Nenhuma transação em ${monthLabel(month)}.\nToque em "+" para adicionar.',
                                  textAlign: TextAlign.center,
                                  style: theme.textTheme.bodyMedium?.copyWith(
                                    color:
                                        theme.colorScheme.onSurfaceVariant,
                                  ),
                                ),
                              ),
                            ],
                          )
                        : ListView.builder(
                            padding: const EdgeInsets.all(16.0),
                            itemCount: days.length,
                            itemBuilder: (context, index) {
                              final day = days[index];
                              final dayTxs = byDay[day]!;
                              final dayIncome = dayTxs
                                  .where((t) =>
                                      t.type == TransactionType.income)
                                  .fold(0, (sum, t) => sum + t.amount);
                              final dayExpense = dayTxs
                                  .where((t) =>
                                      t.type == TransactionType.expense)
                                  .fold(0, (sum, t) => sum + t.amount);
                              final dayBalance = dayIncome - dayExpense;

                              return Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Padding(
                                    padding: const EdgeInsets.symmetric(
                                        vertical: 8.0),
                                    child: Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text(
                                          DateFormat('dd/MM/yyyy')
                                              .format(day),
                                          style: theme.textTheme.titleSmall
                                              ?.copyWith(
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                        Text(
                                          'Saldo do dia: ${CurrencyFormatter.format(dayBalance)}',
                                          style: theme.textTheme.titleSmall
                                              ?.copyWith(
                                            fontWeight: FontWeight.bold,
                                            color: dayBalance >= 0
                                                ? Colors.green.shade700
                                                : Colors.red.shade700,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  ...dayTxs.map((tx) => _buildTile(
                                        context,
                                        ref,
                                        tx,
                                        categories,
                                        accounts,
                                      )),
                                  const SizedBox(height: 12),
                                ],
                              );
                            },
                          ),
                  ),
          ),
          // Rodapé com saldo do mês
          Container(
            padding: const EdgeInsets.all(16.0),
            decoration: BoxDecoration(
              color: theme.colorScheme.surfaceContainerHighest,
              border: Border(
                top: BorderSide(color: theme.colorScheme.outlineVariant),
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Receitas: ${CurrencyFormatter.format(monthIncome)}',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: Colors.green.shade700,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        'Despesas: ${CurrencyFormatter.format(monthExpense)}',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: Colors.red.shade700,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      'Saldo do Mês',
                      style: theme.textTheme.bodySmall,
                    ),
                    Text(
                      CurrencyFormatter.format(monthBalance),
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: monthBalance >= 0
                            ? Colors.green.shade700
                            : Colors.red.shade700,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.push('/transactions/form'),
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildTile(
    BuildContext context,
    WidgetRef ref,
    TransactionEntity tx,
    List<Category> categories,
    List<Account> accounts,
  ) {
    final category = categories.firstWhere(
      (c) => c.id == tx.categoryId,
      orElse: () => Category(
        id: '',
        userId: '',
        name: 'Geral',
        type: tx.type,
        createdAt: DateTime.now(),
      ),
    );
    final account = accounts.firstWhere(
      (a) => a.id == tx.accountId,
      orElse: () => Account(
        id: '',
        userId: '',
        name: 'Conta',
        type: AccountType.checking,
        currentBalance: 0,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
        initialBalance: 0,
      ),
    );

    final isIncome = tx.type == TransactionType.income;
    final isPaid = tx.status == TransactionStatus.paid;
    final catIcon = CategoryIcon.forCategory(
      category.name,
      income: isIncome,
    );

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: catIcon.color.withValues(alpha: 0.15),
          child: Icon(catIcon.icon, color: catIcon.color),
        ),
        title: Text(
          tx.description,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text(
            '${category.name} • ${account.name} • ${DateFormat('dd/MM').format(tx.competenceDate)}'),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              CurrencyFormatter.format(tx.amount),
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 16,
                color:
                    isIncome ? Colors.green.shade700 : Colors.red.shade700,
              ),
            ),
            const SizedBox(height: 4),
            Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color:
                    isPaid ? Colors.blue.shade50 : Colors.orange.shade50,
                borderRadius: BorderRadius.circular(4),
                border: Border.all(
                  color: isPaid
                      ? Colors.blue.shade200
                      : Colors.orange.shade200,
                ),
              ),
              child: Text(
                isPaid ? 'Pago' : 'Pendente',
                style: TextStyle(
                  fontSize: 10,
                  color: isPaid
                      ? Colors.blue.shade800
                      : Colors.orange.shade800,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
        onTap: () => context.push('/transactions/detail', extra: tx),
      ),
    );
  }

  void _showFilterBottomSheet(BuildContext context, WidgetRef ref) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setModalState) {
            final txState = ref.watch(transactionsNotifierProvider);
            final categories = ref.watch(categoriesNotifierProvider);
            final accounts =
                ref.watch(accountsNotifierProvider).accounts;

            String? selectedAccount = txState.filterAccountId;
            String? selectedCategory = txState.filterCategoryId;
            TransactionType? selectedType = txState.filterType;

            return Padding(
              padding: EdgeInsets.only(
                left: 24.0,
                right: 24.0,
                top: 24.0,
                bottom: MediaQuery.of(ctx).viewInsets.bottom + 24.0,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    'Filtrar Transações',
                    style:
                        TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 16),
                  DropdownButtonFormField<TransactionType>(
                    initialValue: selectedType,
                    decoration: const InputDecoration(
                      labelText: 'Tipo',
                      prefixIcon: Icon(Icons.swap_vert),
                    ),
                    items: const [
                      DropdownMenuItem(
                        value: TransactionType.income,
                        child: Text('Receitas'),
                      ),
                      DropdownMenuItem(
                        value: TransactionType.expense,
                        child: Text('Despesas'),
                      ),
                    ],
                    onChanged: (val) => setModalState(() {
                      selectedType = val;
                      ref
                          .read(transactionsNotifierProvider.notifier)
                          .setFilters(
                              type: val, clearType: val == null);
                    }),
                  ),
                  const SizedBox(height: 16),
                  DropdownButtonFormField<String>(
                    initialValue: selectedAccount,
                    decoration: const InputDecoration(
                      labelText: 'Conta',
                      prefixIcon: Icon(Icons.account_balance),
                    ),
                    items: [
                      const DropdownMenuItem(
                        value: null,
                        child: Text('Todas'),
                      ),
                      ...accounts.map((acc) => DropdownMenuItem(
                            value: acc.id,
                            child: Text(acc.name),
                          )),
                    ],
                    onChanged: (val) => setModalState(() {
                      selectedAccount = val;
                      ref
                          .read(transactionsNotifierProvider.notifier)
                          .setFilters(
                              accountId: val, clearAccount: val == null);
                    }),
                  ),
                  const SizedBox(height: 16),
                  DropdownButtonFormField<String>(
                    initialValue: selectedCategory,
                    decoration: const InputDecoration(
                      labelText: 'Categoria',
                      prefixIcon: Icon(Icons.category_outlined),
                    ),
                    items: [
                      const DropdownMenuItem(
                        value: null,
                        child: Text('Todas'),
                      ),
                      ...categories.map((cat) => DropdownMenuItem(
                            value: cat.id,
                            child: Text(cat.name),
                          )),
                    ],
                    onChanged: (val) => setModalState(() {
                      selectedCategory = val;
                      ref
                          .read(transactionsNotifierProvider.notifier)
                          .setFilters(
                              categoryId: val,
                              clearCategory: val == null);
                    }),
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton(
                    onPressed: () {
                      ref
                          .read(transactionsNotifierProvider.notifier)
                          .setFilters(
                            clearType: true,
                            clearAccount: true,
                            clearCategory: true,
                          );
                      Navigator.pop(ctx);
                    },
                    child: const Text('Limpar Filtros'),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}
