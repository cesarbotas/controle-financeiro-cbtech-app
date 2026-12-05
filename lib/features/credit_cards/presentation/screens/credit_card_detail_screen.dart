import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:controle_financeiro/core/utils/currency_formatter.dart';
import 'package:controle_financeiro/features/credit_cards/application/credit_cards_providers.dart';
import 'package:controle_financeiro/features/credit_cards/domain/entities/credit_card.dart';
import 'package:controle_financeiro/features/credit_cards/domain/entities/invoice.dart';

class CreditCardDetailScreen extends ConsumerWidget {
  const CreditCardDetailScreen({super.key, required this.card});

  static const routeName = '/credit-cards/detail';
  final CreditCard card;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final invoiceRepo = ref.watch(invoiceRepositoryProvider);
    final purchasesAsync = ref.watch(cardPurchasesProvider(card.id));

    return Scaffold(
      appBar: AppBar(
        leading: const BackButton(),
        title: Text(card.name),
        actions: [
          IconButton(
            icon: Icon(Icons.delete_outline, color: theme.colorScheme.error),
            tooltip: 'Excluir Cartão',
            onPressed: () => _confirmDeleteCard(context, ref),
          ),
        ],
      ),
      body: FutureBuilder<List<Invoice>>(
        future: invoiceRepo.getInvoicesForCard(card.id),
        builder: (context, snapshot) {
          final invoices = snapshot.data ?? [];

          return ListView(
            padding: const EdgeInsets.all(20.0),
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (card.brand != null || card.lastFourDigits != null)
                        Row(
                          children: [
                            if (card.brand != null)
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 8, vertical: 2),
                                decoration: BoxDecoration(
                                  color: theme.colorScheme.primaryContainer,
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Text(
                                  card.brand!,
                                  style: theme.textTheme.labelSmall?.copyWith(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            const SizedBox(width: 8),
                            if (card.lastFourDigits != null)
                              Text(
                                '•••• ${card.lastFourDigits}',
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  color: theme.colorScheme.onSurfaceVariant,
                                ),
                              ),
                          ],
                        ),
                      const SizedBox(height: 12),
                      Text(
                        'Limite Disponível',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        CurrencyFormatter.format(card.availableLimit),
                        style: theme.textTheme.headlineMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: Colors.green.shade700,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                              'Limite Total: ${CurrencyFormatter.format(card.limitAmount)}'),
                          Text('Fechamento: Dia ${card.closingDay}'),
                        ],
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const SizedBox.shrink(),
                          Text('Vencimento: Dia ${card.dueDay}'),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),
              // Compras do cartão
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Compras',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  TextButton.icon(
                    onPressed: () =>
                        context.push('/credit-cards/purchase', extra: card),
                    icon: const Icon(Icons.add),
                    label: const Text('Nova Compra'),
                  ),
                ],
              ),
              purchasesAsync.when(
                loading: () =>
                    const Center(child: CircularProgressIndicator()),
                error: (e, _) => Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Text(
                    'Erro ao carregar compras: $e',
                    style: TextStyle(color: theme.colorScheme.error),
                  ),
                ),
                data: (purchases) {
                  if (purchases.isEmpty) {
                    return Card(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                            vertical: 32.0, horizontal: 24.0),
                        child: Column(
                          children: [
                            Icon(
                              Icons.shopping_bag_outlined,
                              size: 48,
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                            const SizedBox(height: 12),
                            Text(
                              'Nenhuma compra registrada',
                              style: theme.textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Toque em "Nova Compra" para adicionar.',
                              textAlign: TextAlign.center,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                            const SizedBox(height: 16),
                            ElevatedButton.icon(
                              onPressed: () => context.push(
                                  '/credit-cards/purchase',
                                  extra: card),
                              icon: const Icon(Icons.add),
                              label: const Text('Nova Compra'),
                            ),
                          ],
                        ),
                      ),
                    );
                  }
                  return Column(
                    children: purchases.map((purchase) {                      final installmentsAsync = ref
                          .watch(purchaseInstallmentsProvider(purchase.id));
                      return Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        child: Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(
                                    child: Text(
                                      purchase.description,
                                      style: const TextStyle(
                                          fontWeight: FontWeight.bold),
                                    ),
                                  ),
                                  Text(
                                    CurrencyFormatter
                                        .format(purchase.totalAmount),
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 16,
                                    ),
                                  ),
                                  IconButton(
                                    icon: Icon(Icons.edit_outlined,
                                        color: theme.colorScheme.primary,
                                        size: 20),
                                    tooltip: 'Editar Compra',
                                    onPressed: () => context.push(
                                        '/credit-cards/purchase',
                                        extra: purchase),
                                  ),
                                  IconButton(
                                    icon: Icon(
                                      Icons.delete_outline,
                                      color: theme.colorScheme.error,
                                      size: 20,
                                    ),
                                    tooltip: 'Excluir Compra',
                                    onPressed: () => _confirmDeletePurchase(
                                        context, ref, purchase.id),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Data: ${DateFormat('dd/MM/yyyy').format(purchase.purchaseDate)} • ${purchase.installmentsCount}x',
                                style: theme.textTheme.bodySmall,
                              ),
                              installmentsAsync.when(
                                loading: () => const SizedBox.shrink(),
                                error: (_, _) => const SizedBox.shrink(),
                                data: (installments) => Column(
                                  children: installments.map((inst) {
                                    final invoiceMonth =
                                        '${inst.installmentNumber}ª parcela';
                                    return Padding(
                                      padding: const EdgeInsets.symmetric(
                                          vertical: 2.0),
                                      child: Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          Text(
                                            invoiceMonth,
                                            style:
                                                theme.textTheme.bodySmall,
                                          ),
                                          Text(
                                            '${CurrencyFormatter.format(inst.amount)} • ${inst.status == 'paid' ? 'Paga' : 'Pendente'}',
                                            style:
                                                theme.textTheme.bodySmall?.copyWith(
                                              color: inst.status == 'paid'
                                                  ? Colors
                                                      .green.shade700
                                                  : Colors.orange
                                                      .shade700,
                                            ),
                                          ),
                                        ],
                                      ),
                                    );
                                  }).toList(),
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    }).toList(),
                  );
                },
              ),
              const SizedBox(height: 24),
              Text(
                'Faturas',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              if (invoices.isEmpty)
                Card(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                        vertical: 32.0, horizontal: 24.0),
                    child: Column(
                      children: [
                        Icon(
                          Icons.receipt_long_outlined,
                          size: 48,
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'Nenhuma fatura ainda',
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'As faturas são geradas automaticamente quando você adiciona uma compra.',
                          textAlign: TextAlign.center,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                )
              else
                ...invoices.map((inv) {
                  final isPaid = inv.status == InvoiceStatus.paid;
                  return Card(
                    margin: const EdgeInsets.only(bottom: 12),
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Text(
                                  'Fatura ${_getMonthName(inv.month)}/${inv.year}',
                                  style:
                                      theme.textTheme.titleSmall?.copyWith(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 8, vertical: 4),
                                decoration: BoxDecoration(
                                  color: isPaid
                                      ? Colors.green.withValues(alpha: 0.15)
                                      : Colors.orange.withValues(alpha: 0.15),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  _getStatusText(inv.status),
                                  style:
                                      theme.textTheme.labelSmall?.copyWith(
                                    color: isPaid
                                        ? Colors.green.shade700
                                        : Colors.orange.shade700,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'Venc: ${DateFormat('dd/MM/yyyy').format(inv.dueDate)}',
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color:
                                      theme.colorScheme.onSurfaceVariant,
                                ),
                              ),
                              Text(
                                CurrencyFormatter.format(inv.totalAmount),
                                style:
                                    theme.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: isPaid
                                      ? Colors.green.shade700
                                      : Colors.red.shade700,
                                ),
                              ),
                            ],
                          ),
                          if (!isPaid) ...[
                            const SizedBox(height: 8),
                            SizedBox(
                              width: double.infinity,
                              child: OutlinedButton.icon(
                                onPressed: () => context.push(
                                    '/credit-cards/pay-invoice',
                                    extra: inv),
                                icon: const Icon(Icons.payment, size: 16),
                                label: const Text('Pagar Fatura'),
                                style: OutlinedButton.styleFrom(
                                  padding: const EdgeInsets.symmetric(
                                      vertical: 8),
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  );
                }),
            ],
          );
        },
      ),
    );
  }

  Future<void> _confirmDeleteCard(BuildContext context, WidgetRef ref) async {
    final theme = Theme.of(context);
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Excluir Cartão?'),
        content: const Text(
            'Todas as compras, parcelas e faturas deste cartão serão apagadas. '
            'Esta ação não pode ser desfeita.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: TextButton.styleFrom(
              foregroundColor: theme.colorScheme.error,
            ),
            child: const Text('Excluir'),
          ),
        ],
      ),
    );

    if (confirm == true && context.mounted) {
      await ref.read(creditCardsNotifierProvider.notifier).deleteCard(card.id);
      if (context.mounted) context.pop();
    }
  }

  Future<void> _confirmDeletePurchase(
    BuildContext context,
    WidgetRef ref,
    String purchaseId,
  ) async {
    final theme = Theme.of(context);
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Excluir Compra?'),
        content: const Text(
            'A compra e suas parcelas serão removidas e o limite do cartão '
            'restaurado. Compras com parcelas pagas não podem ser excluídas.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: TextButton.styleFrom(
              foregroundColor: theme.colorScheme.error,
            ),
            child: const Text('Excluir'),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    final ok = await ref
        .read(creditCardsNotifierProvider.notifier)
        .deletePurchase(purchaseId);

    if (!context.mounted) return;
    if (!ok) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
              'Não é possível excluir: esta compra já tem parcelas pagas.'),
          backgroundColor: Colors.redAccent,
        ),
      );
    } else {
      ref.invalidate(cardPurchasesProvider(card.id));
    }
  }

  String _getMonthName(int month) {
    const months = [
      'Janeiro', 'Fevereiro', 'Março', 'Abril', 'Maio', 'Junho',
      'Julho', 'Agosto', 'Setembro', 'Outubro', 'Novembro', 'Dezembro'
    ];
    return months[month - 1];
  }

  String _getStatusText(InvoiceStatus status) {
    switch (status) {
      case InvoiceStatus.open:
        return 'Aberta';
      case InvoiceStatus.closed:
        return 'Fechada';
      case InvoiceStatus.partiallyPaid:
        return 'Parcialmente Paga';
      case InvoiceStatus.paid:
        return 'Paga';
    }
  }
}
