import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:controle_financeiro/core/utils/currency_formatter.dart';
import 'package:controle_financeiro/features/credit_cards/application/credit_cards_providers.dart';
import 'package:controle_financeiro/features/credit_cards/domain/entities/credit_card.dart';

class CreditCardsScreen extends ConsumerWidget {
  const CreditCardsScreen({super.key});

  static const routeName = '/credit-cards';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final cardState = ref.watch(creditCardsNotifierProvider);
    final activeCards = cardState.cards.where((c) => c.status == CardStatus.active).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Cartões de Crédito'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add_shopping_cart),
            onPressed: () => context.push('/credit-cards/purchase'),
            tooltip: 'Nova Compra',
          ),
        ],
      ),
      body: cardState.isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: () async {
                await ref.read(creditCardsNotifierProvider.notifier).loadCards();
              },
              child: activeCards.isEmpty
                  ? Center(
                      child: Padding(
                        padding: const EdgeInsets.all(32.0),
                        child: Text(
                          'Nenhum cartão cadastrado.\nToque em "Novo Cartão" para começar.',
                          textAlign: TextAlign.center,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.all(16.0),
                      itemCount: activeCards.length,
                      itemBuilder: (context, index) {
                        final card = activeCards[index];
                        final usedLimit = card.limitAmount - card.availableLimit;
                        final progress = card.limitAmount > 0
                            ? (usedLimit / card.limitAmount).clamp(0.0, 1.0)
                            : 0.0;

                        return Card(
                          margin: const EdgeInsets.only(bottom: 16),
                          child: InkWell(
                            onTap: () => context.push('/credit-cards/detail', extra: card),
                            borderRadius: BorderRadius.circular(16),
                            child: Padding(
                              padding: const EdgeInsets.all(20.0),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        card.name,
                                        style: theme.textTheme.titleMedium?.copyWith(
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      if (card.brand != null)
                                        Container(
                                          margin: const EdgeInsets.only(left: 8),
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
                                      if (card.lastFourDigits != null)
                                        Text(
                                          '•••• ${card.lastFourDigits}',
                                          style: theme.textTheme.bodyMedium?.copyWith(
                                            color: theme.colorScheme.onSurfaceVariant,
                                          ),
                                        ),
                                    ],
                                  ),
                                  const SizedBox(height: 16),
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        'Disponível: ${CurrencyFormatter.format(card.availableLimit)}',
                                        style: TextStyle(
                                          color: Colors.green.shade700,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      Text(
                                        'Limite: ${CurrencyFormatter.format(card.limitAmount)}',
                                        style: theme.textTheme.bodySmall,
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 8),
                                  LinearProgressIndicator(
                                    value: progress,
                                    backgroundColor: Colors.grey.shade200,
                                    color: progress > 0.8 ? Colors.red : theme.colorScheme.primary,
                                    minHeight: 8,
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                  const SizedBox(height: 12),
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        'Fechamento: Dia ${card.closingDay}',
                                        style: theme.textTheme.bodySmall,
                                      ),
                                      Text(
                                        'Vencimento: Dia ${card.dueDay}',
                                        style: theme.textTheme.bodySmall,
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    ),
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push('/credit-cards/form'),
        icon: const Icon(Icons.add),
        label: const Text('Novo Cartão'),
      ),
    );
  }
}
