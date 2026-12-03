import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:controle_financeiro/core/utils/currency_formatter.dart';
import 'package:controle_financeiro/features/transactions/application/transactions_providers.dart';
import 'package:controle_financeiro/features/categories/domain/entities/category.dart';
import 'package:controle_financeiro/features/credit_cards/application/credit_cards_providers.dart';
import 'package:controle_financeiro/features/credit_cards/domain/entities/credit_card.dart';

class CreditCardPurchaseFormScreen extends ConsumerStatefulWidget {
  const CreditCardPurchaseFormScreen({super.key, this.initialCardId});

  static const routeName = '/credit-cards/purchase';
  final String? initialCardId;

  @override
  ConsumerState<CreditCardPurchaseFormScreen> createState() =>
      _CreditCardPurchaseFormScreenState();
}

class _CreditCardPurchaseFormScreenState
    extends ConsumerState<CreditCardPurchaseFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _descriptionController = TextEditingController();
  final _amountController = TextEditingController();
  final _installmentsController = TextEditingController(text: '1');
  final _notesController = TextEditingController();

  String? _cardId;
  String? _categoryId;
  final DateTime _purchaseDate = DateTime.now();
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _cardId = widget.initialCardId;
  }

  @override
  void dispose() {
    _descriptionController.dispose();
    _amountController.dispose();
    _installmentsController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() => _errorMessage = null);
    if (_formKey.currentState?.validate() ?? false) {
      if (_cardId == null || _categoryId == null) {
        setState(() => _errorMessage = 'Selecione o cartão e a categoria');
        return;
      }

      final amount = CurrencyFormatter.parseToCentavos(_amountController.text);
      final installmentsCount = int.tryParse(_installmentsController.text) ?? 1;

      if (amount <= 0) {
        setState(() => _errorMessage = 'Informe um valor válido');
        return;
      }
      if (installmentsCount < 1) {
        setState(() => _errorMessage = 'Número de parcelas inválido');
        return;
      }

      try {
        await ref.read(creditCardsNotifierProvider.notifier).createPurchase(
              creditCardId: _cardId!,
              categoryId: _categoryId!,
              description: _descriptionController.text.trim(),
              totalAmount: amount,
              purchaseDate: _purchaseDate,
              installmentsCount: installmentsCount,
              notes: _notesController.text.trim().isEmpty ? null : _notesController.text.trim(),
            );

        if (mounted) context.pop();
      } catch (e) {
        setState(() => _errorMessage = e.toString().replaceAll('Exception: ', ''));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cardState = ref.watch(creditCardsNotifierProvider);
    final activeCards = cardState.cards.where((c) => c.status == CardStatus.active).toList();
    final categories = ref.watch(categoriesNotifierProvider)
        .where((c) => c.type == TransactionType.expense)
        .toList();

    return Scaffold(
      appBar: AppBar(
        leading: const BackButton(),
        title: const Text('Nova Compra no Cartão'),
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(20.0),
            children: [
              DropdownButtonFormField<String>(
                initialValue: _cardId,
                decoration: const InputDecoration(
                  labelText: 'Cartão de Crédito',
                  prefixIcon: Icon(Icons.credit_card),
                ),
                items: activeCards.map((card) {
                  return DropdownMenuItem(
                    value: card.id,
                    child: Text('${card.name} (Disp: ${CurrencyFormatter.format(card.availableLimit)})'),
                  );
                }).toList(),
                onChanged: (val) => setState(() => _cardId = val),
                validator: (val) => val == null ? 'Selecione o cartão' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _descriptionController,
                decoration: const InputDecoration(
                  labelText: 'Descrição da Compra',
                  hintText: 'Ex: Eletrônicos, Passagem aérea',
                  prefixIcon: Icon(Icons.description_outlined),
                ),
                validator: (val) => val == null || val.trim().isEmpty ? 'Informe a descrição' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _amountController,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(
                  labelText: 'Valor Total (R\$)',
                  hintText: '0,00',
                  prefixIcon: Icon(Icons.attach_money),
                ),
                validator: (val) => val == null || val.trim().isEmpty ? 'Informe o valor' : null,
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                initialValue: _categoryId,
                decoration: const InputDecoration(
                  labelText: 'Categoria',
                  prefixIcon: Icon(Icons.category_outlined),
                ),
                items: categories.map((cat) {
                  return DropdownMenuItem(
                    value: cat.id,
                    child: Text(cat.name),
                  );
                }).toList(),
                onChanged: (val) => setState(() => _categoryId = val),
                validator: (val) => val == null ? 'Selecione a categoria' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _installmentsController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Número de Parcelas',
                  prefixIcon: Icon(Icons.repeat),
                ),
                validator: (val) {
                  final n = int.tryParse(val ?? '');
                  if (n == null || n < 1) return 'Informe 1 ou mais parcelas';
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _notesController,
                maxLines: 2,
                decoration: const InputDecoration(
                  labelText: 'Observações (Opcional)',
                  prefixIcon: Icon(Icons.note_outlined),
                ),
              ),
              if (_errorMessage != null) ...[
                const SizedBox(height: 16),
                Text(
                  _errorMessage!,
                  style: TextStyle(color: theme.colorScheme.error),
                  textAlign: TextAlign.center,
                ),
              ],
              const SizedBox(height: 32),
              ElevatedButton(
                onPressed: _submit,
                child: const Text('Salvar Compra'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
