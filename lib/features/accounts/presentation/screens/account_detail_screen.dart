import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:controle_financeiro/core/utils/currency_formatter.dart';
import 'package:controle_financeiro/features/accounts/application/accounts_providers.dart';
import 'package:controle_financeiro/features/accounts/domain/entities/account.dart';

class AccountDetailScreen extends ConsumerWidget {
  const AccountDetailScreen({super.key, required this.account});

  static const routeName = '/accounts/detail';
  final Account account;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final accountsState = ref.watch(accountsNotifierProvider);
    final currentAccount = accountsState.accounts.firstWhere(
      (a) => a.id == account.id,
      orElse: () => account,
    );

    return Scaffold(
      appBar: AppBar(
        leading: const BackButton(),
        title: Text(currentAccount.name),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit_outlined),
            onPressed: () => context.push('/accounts/form', extra: currentAccount),
            tooltip: 'Editar',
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
                    'Saldo Atual',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    CurrencyFormatter.format(currentAccount.currentBalance),
                    style: theme.textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: currentAccount.currentBalance < 0
                          ? Colors.red
                          : Colors.green.shade700,
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Divider(),
                  const SizedBox(height: 16),
                  _buildDetailRow(
                      context, 'Tipo', Account.typeToString(currentAccount.type)),
                  if (currentAccount.institution != null) ...[
                    const SizedBox(height: 8),
                    _buildDetailRow(
                        context, 'Instituição', currentAccount.institution!),
                  ],
                  const SizedBox(height: 8),
                  _buildDetailRow(
                      context,
                      'Saldo Inicial',
                      CurrencyFormatter.format(currentAccount.initialBalance)),
                  const SizedBox(height: 8),
                  _buildDetailRow(
                      context,
                      'Status',
                      currentAccount.status == AccountStatus.active
                          ? 'Ativa'
                          : 'Arquivada'),
                  if (currentAccount.notes != null) ...[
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
                    Text(currentAccount.notes!),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          if (currentAccount.status == AccountStatus.active)
            OutlinedButton.icon(
              onPressed: () async {
                await ref
                    .read(accountsNotifierProvider.notifier)
                    .archiveAccount(currentAccount.id);
                if (context.mounted) context.pop();
              },
              icon: const Icon(Icons.archive_outlined),
              label: const Text('Arquivar Conta'),
              style: OutlinedButton.styleFrom(
                foregroundColor: theme.colorScheme.error,
                side: BorderSide(color: theme.colorScheme.error),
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
