import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:controle_financeiro/core/utils/currency_formatter.dart';
import 'package:controle_financeiro/features/transactions/application/transactions_providers.dart';
import 'package:controle_financeiro/features/transactions/domain/entities/transaction_entity.dart';
import 'package:controle_financeiro/features/categories/domain/entities/category.dart';
import 'package:controle_financeiro/features/accounts/application/accounts_providers.dart';
import 'package:controle_financeiro/features/accounts/domain/entities/account.dart';

class TransactionDetailScreen extends ConsumerWidget {
  const TransactionDetailScreen({super.key, required this.transaction});

  static const routeName = '/transactions/detail';
  final TransactionEntity transaction;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final categories = ref.watch(categoriesNotifierProvider);
    final accounts = ref.watch(accountsNotifierProvider).accounts;

    final category = categories.firstWhere(
      (c) => c.id == transaction.categoryId,
      orElse: () => Category(
        id: '',
        userId: '',
        name: 'Geral',
        type: transaction.type,
        createdAt: DateTime.now(),
      ),
    );
    final account = accounts.firstWhere(
      (a) => a.id == transaction.accountId,
      orElse: () => Account(
        id: '',
        userId: '',
        name: 'Conta removida',
        type: AccountType.other,
        initialBalance: 0,
        currentBalance: 0,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      ),
    );

    final isIncome = transaction.type == TransactionType.income;
    final isPaid = transaction.status == TransactionStatus.paid;

    return Scaffold(
      appBar: AppBar(
        leading: const BackButton(),
        title: Text(transaction.description),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit_outlined),
            onPressed: () =>
                context.push('/transactions/form', extra: transaction),
            tooltip: 'Editar',
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline),
            onPressed: () async {
              final confirm = await showDialog<bool>(
                context: context,
                builder: (ctx) => AlertDialog(
                  title: const Text('Excluir Transação?'),
                  content: const Text(
                      'Esta ação não pode ser desfeita. Deseja excluir esta transação?'),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(ctx, false),
                      child: const Text('Cancelar'),
                    ),
                    TextButton(
                      onPressed: () => Navigator.pop(ctx, true),
                      style: TextButton.styleFrom(
                        foregroundColor: Theme.of(ctx).colorScheme.error,
                      ),
                      child: const Text('Excluir'),
                    ),
                  ],
                ),
              );
              if (confirm == true) {
                await ref
                    .read(transactionsNotifierProvider.notifier)
                    .deleteTransaction(transaction.id);
                if (context.mounted) context.pop();
              }
            },
            tooltip: 'Excluir',
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(20.0),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                children: [
                  Text(
                    isIncome ? 'Receita' : 'Despesa',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    CurrencyFormatter.format(transaction.amount),
                    style: theme.textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: isIncome ? Colors.green.shade700 : Colors.red.shade700,
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Divider(),
                  const SizedBox(height: 16),
                  _buildDetailRow(context, 'Descrição', transaction.description),
                  const SizedBox(height: 8),
                  _buildDetailRow(context, 'Conta', account.name),
                  const SizedBox(height: 8),
                  _buildDetailRow(context, 'Categoria', category.name),
                  const SizedBox(height: 8),
                  _buildDetailRow(
                      context,
                      'Data',
                      DateFormat('dd/MM/yyyy')
                          .format(transaction.competenceDate)),
                  const SizedBox(height: 8),
                  _buildDetailRow(
                      context, 'Status', isPaid ? 'Pago' : 'Pendente'),
                  if (transaction.notes != null) ...[
                    const SizedBox(height: 16),
                    const Divider(),
                    const SizedBox(height: 8),
                    Text(
                      'Observações',
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(transaction.notes!),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          if (!isPaid)
            ElevatedButton.icon(
              onPressed: () async {
                await ref
                    .read(transactionsNotifierProvider.notifier)
                    .markAsPaid(transaction.id);
                if (context.mounted) context.pop();
              },
              icon: const Icon(Icons.check),
              label: const Text('Marcar como Pago / Recebido'),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(BuildContext context, String label, String value) {
    final theme = Theme.of(context);
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: theme.textTheme.bodyMedium),
        Text(value,
            style: theme.textTheme.bodyMedium
                ?.copyWith(fontWeight: FontWeight.bold)),
      ],
    );
  }
}
