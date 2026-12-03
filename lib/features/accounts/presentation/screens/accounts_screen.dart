import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:controle_financeiro/core/utils/currency_formatter.dart';
import 'package:controle_financeiro/features/accounts/application/accounts_providers.dart';
import 'package:controle_financeiro/features/accounts/domain/entities/account.dart';

class AccountsScreen extends ConsumerWidget {
  const AccountsScreen({super.key});

  static const routeName = '/accounts';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final accountsState = ref.watch(accountsNotifierProvider);
    final activeAccounts = accountsState.accounts
        .where((a) => a.status == AccountStatus.active)
        .toList();
    final archivedAccounts = accountsState.accounts
        .where((a) => a.status == AccountStatus.archived)
        .toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Minhas Contas'),
        actions: [
          IconButton(
            icon: const Icon(Icons.swap_horiz),
            onPressed: () => context.push('/accounts/transfer'),
            tooltip: 'Transferência',
          ),
        ],
      ),
      body: accountsState.isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: () async {
                await ref.read(accountsNotifierProvider.notifier).loadData();
              },
              child: ListView(
                padding: const EdgeInsets.all(16.0),
                children: [
                  // Total Balance Card
                  Card(
                    color: theme.colorScheme.primaryContainer,
                    child: Padding(
                      padding: const EdgeInsets.all(20.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Saldo Total Consolidado',
                            style: theme.textTheme.titleSmall?.copyWith(
                              color: theme.colorScheme.onPrimaryContainer,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            CurrencyFormatter.format(accountsState.totalBalance),
                            style: theme.textTheme.headlineMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: theme.colorScheme.onPrimaryContainer,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Contas Ativas (${activeAccounts.length})',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      TextButton.icon(
                        onPressed: () => context.push('/accounts/form'),
                        icon: const Icon(Icons.add),
                        label: const Text('Nova Conta'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  if (activeAccounts.isEmpty)
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(32.0),
                        child: Center(
                          child: Text(
                            'Nenhuma conta cadastrada.\nToque em "Nova Conta" para começar.',
                            textAlign: TextAlign.center,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ),
                      ),
                    )
                  else
                    ...activeAccounts.map((account) => Card(
                          margin: const EdgeInsets.only(bottom: 12),
                          child: ListTile(
                            leading: CircleAvatar(
                              backgroundColor: theme.colorScheme.primaryContainer,
                              child: Icon(
                                _getAccountIcon(account.type),
                                color: theme.colorScheme.primary,
                              ),
                            ),
                            title: Text(
                              account.name,
                              style: const TextStyle(fontWeight: FontWeight.bold),
                            ),
                            subtitle: Text(
                              '${Account.typeToString(account.type)}${account.institution != null ? ' • ${account.institution}' : ''}',
                            ),
                            trailing: Text(
                              CurrencyFormatter.format(account.currentBalance),
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                                color: account.currentBalance < 0
                                    ? Colors.red
                                    : Colors.green.shade700,
                              ),
                            ),
                            onTap: () => context.push('/accounts/detail', extra: account),
                          ),
                        )),
                  if (archivedAccounts.isNotEmpty) ...[
                    const SizedBox(height: 24),
                    Text(
                      'Contas Arquivadas (${archivedAccounts.length})',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: theme.colorScheme.outline,
                      ),
                    ),
                    const SizedBox(height: 8),
                    ...archivedAccounts.map((account) => Card(
                          color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.5),
                          margin: const EdgeInsets.only(bottom: 8),
                          child: ListTile(
                            leading: const Icon(Icons.archive_outlined),
                            title: Text(account.name),
                            subtitle: Text(Account.typeToString(account.type)),
                            trailing: Text(
                              CurrencyFormatter.format(account.currentBalance),
                            ),
                            onTap: () => context.push('/accounts/detail', extra: account),
                          ),
                        )),
                  ],
                ],
              ),
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push('/accounts/transfer'),
        icon: const Icon(Icons.swap_horiz),
        label: const Text('Transferir'),
      ),
    );
  }

  IconData _getAccountIcon(AccountType type) {
    switch (type) {
      case AccountType.checking:
        return Icons.account_balance;
      case AccountType.savings:
        return Icons.savings;
      case AccountType.cash:
        return Icons.payments;
      case AccountType.digitalWallet:
        return Icons.account_balance_wallet;
      case AccountType.investment:
        return Icons.trending_up;
      case AccountType.other:
        return Icons.credit_card;
    }
  }
}
