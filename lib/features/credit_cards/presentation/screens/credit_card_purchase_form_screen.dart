import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:controle_financeiro/core/utils/currency_formatter.dart';
import 'package:controle_financeiro/features/transactions/application/transactions_providers.dart';
import 'package:controle_financeiro/features/categories/domain/entities/category.dart';
import 'package:controle_financeiro/features/credit_cards/application/credit_cards_providers.dart';
import 'package:controle_financeiro/features/credit_cards/domain/entities/credit_card.dart';
import 'package:controle_financeiro/features/credit_cards/domain/entities/invoice.dart';

class CreditCardPurchaseFormScreen extends ConsumerStatefulWidget {
  const CreditCardPurchaseFormScreen({
    super.key,
    this.initialCardId,
    this.purchase,
  });

  static const routeName = '/credit-cards/purchase';
  final String? initialCardId;
  final CreditCardPurchase? purchase;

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
  DateTime _purchaseDate = DateTime.now();
  String? _errorMessage;

  bool get _isEditing => widget.purchase != null;

  @override
  void initState() {
    super.initState();
    _cardId = widget.initialCardId;
    if (_isEditing) {
      final purchase = widget.purchase!;
      _cardId = purchase.creditCardId;
      _categoryId = purchase.categoryId;
      _descriptionController.text = purchase.description;
      _amountController.text = CurrencyFormatter.formatRaw(purchase.totalAmount);
      _installmentsController.text = purchase.installmentsCount.toString();
      _notesController.text = purchase.notes ?? '';
      _purchaseDate = purchase.purchaseDate;
    }
  }

  @override
  void dispose() {
    _descriptionController.dispose();
    _amountController.dispose();
    _installmentsController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _pickPurchaseDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _purchaseDate,
      firstDate: DateTime(2000),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null) {
      setState(() => _purchaseDate = picked);
    }
  }

  Future<void> _submit() async {
    setState(() => _errorMessage = null);
    if (_formKey.currentState?.validate() ?? false) {
      if (_cardId == null || _categoryId == null) {
        setState(() => _errorMessage = 'Selecione o cartão e a categoria');
        return;
      }

      try {
        if (_isEditing) {
          await ref.read(creditCardsNotifierProvider.notifier).updatePurchase(
                purchase: widget.purchase!,
                categoryId: _categoryId!,
                description: _descriptionController.text.trim(),
                purchaseDate: _purchaseDate,
                notes: _notesController.text.trim().isEmpty
                    ? null
                    : _notesController.text.trim(),
              );
        } else {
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

          await ref.read(creditCardsNotifierProvider.notifier).createPurchase(
                creditCardId: _cardId!,
                categoryId: _categoryId!,
                description: _descriptionController.text.trim(),
                totalAmount: amount,
                purchaseDate: _purchaseDate,
                installmentsCount: installmentsCount,
                notes: _notesController.text.trim().isEmpty
                    ? null
                    : _notesController.text.trim(),
              );
        }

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
    final activeCards =
        cardState.cards.where((c) => c.status == CardStatus.active).toList();
    final categories = ref
        .watch(categoriesNotifierProvider)
        .where((c) => c.type == TransactionType.expense)
        .toList();

    return Scaffold(
      appBar: AppBar(
        leading: const BackButton(),
        title: Text(_isEditing ? 'Editar Compra' : 'Nova Compra no Cartão'),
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
                    child: Text(
                        '${card.name} (Disp: ${CurrencyFormatter.format(card.availableLimit)})'),
                  );
                }).toList(),
                onChanged: _isEditing
                    ? null
                    : (val) => setState(() => _cardId = val),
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
                validator: (val) =>
                    val == null || val.trim().isEmpty ? 'Informe a descrição' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _amountController,
                readOnly: _isEditing,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                decoration: InputDecoration(
                  labelText: 'Valor Total (R\$)',
                  hintText: _isEditing
                      ? 'Valor e parcelas não podem ser alterados (afetam faturas já geradas)'
                      : '0,00',
                  prefixIcon: const Icon(Icons.attach_money),
                ),
                validator: _isEditing
                    ? null
                    : (val) =>
                        val == null || val.trim().isEmpty ? 'Informe o valor' : null,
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
                readOnly: _isEditing,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: 'Número de Parcelas',
                  prefixIcon: const Icon(Icons.repeat),
                  hintText: _isEditing
                      ? 'Valor e parcelas não podem ser alterados (afetam faturas já geradas)'
                      : null,
                ),
                validator: _isEditing
                    ? null
                    : (val) {
                        final n = int.tryParse(val ?? '');
                        if (n == null || n < 1) return 'Informe 1 ou mais parcelas';
                        return null;
                      },
              ),
              const SizedBox(height: 16),
              InkWell(
                onTap: _pickPurchaseDate,
                borderRadius: BorderRadius.circular(8),
                child: InputDecorator(
                  decoration: InputDecoration(
                    labelText: 'Data de Lançamento',
                    prefixIcon: const Icon(Icons.calendar_today_outlined),
                    suffixIcon: const Icon(Icons.chevron_right),
                    border: const OutlineInputBorder(),
                  ),
                  child: Text(DateFormat('dd/MM/yyyy').format(_purchaseDate)),
                ),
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
                child: Text(_isEditing ? 'Salvar Alterações' : 'Salvar Compra'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

