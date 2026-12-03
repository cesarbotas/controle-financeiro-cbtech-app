import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:controle_financeiro/core/utils/currency_formatter.dart';
import 'package:controle_financeiro/features/accounts/application/accounts_providers.dart';
import 'package:controle_financeiro/features/accounts/domain/entities/account.dart';
import 'package:controle_financeiro/features/credit_cards/application/credit_cards_providers.dart';

const cardBrands = <String>[
  'Visa',
  'Mastercard',
  'Elo',
  'American Express',
  'Hipercard',
  'Diners Club',
  'Discover',
  'Outra',
];

class CreditCardFormScreen extends ConsumerStatefulWidget {
  const CreditCardFormScreen({super.key});

  static const routeName = '/credit-cards/form';

  @override
  ConsumerState<CreditCardFormScreen> createState() => _CreditCardFormScreenState();
}

class _CreditCardFormScreenState extends ConsumerState<CreditCardFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _institutionController = TextEditingController();
  final _lastFourController = TextEditingController();
  final _limitController = TextEditingController();
  final _closingDayController = TextEditingController(text: '25');
  final _dueDayController = TextEditingController(text: '5');

  String? _paymentAccountId;
  String? _brand;

  @override
  void dispose() {
    _nameController.dispose();
    _institutionController.dispose();
    _lastFourController.dispose();
    _limitController.dispose();
    _closingDayController.dispose();
    _dueDayController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_formKey.currentState?.validate() ?? false) {
      if (_paymentAccountId == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Selecione a conta para pagamento da fatura')),
        );
        return;
      }

      final limit = CurrencyFormatter.parseToCentavos(_limitController.text);
      final closingDay = int.tryParse(_closingDayController.text) ?? 25;
      final dueDay = int.tryParse(_dueDayController.text) ?? 5;

      await ref.read(creditCardsNotifierProvider.notifier).createCreditCard(
            name: _nameController.text.trim(),
            institution: _institutionController.text.trim().isEmpty ? null : _institutionController.text.trim(),
            brand: _brand,
            lastFourDigits: _lastFourController.text.trim().isEmpty ? null : _lastFourController.text.trim(),
            limitAmount: limit,
            closingDay: closingDay,
            dueDay: dueDay,
            paymentAccountId: _paymentAccountId!,
          );

      if (mounted) context.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final accounts = ref.watch(accountsNotifierProvider).accounts
        .where((a) => a.status == AccountStatus.active)
        .toList();

    return Scaffold(
      appBar: AppBar(
        leading: const BackButton(),
        title: const Text('Novo Cartão de Crédito'),
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(20.0),
            children: [
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: 'Nome do Cartão',
                  hintText: 'Ex: Nubank Ultravioleta, Visa Infinite',
                  prefixIcon: Icon(Icons.credit_card),
                ),
                validator: (val) => val == null || val.trim().isEmpty ? 'Informe o nome' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _institutionController,
                decoration: const InputDecoration(
                  labelText: 'Instituição / Banco (Opcional)',
                  hintText: 'Ex: Nubank, Itaú',
                  prefixIcon: Icon(Icons.business_outlined),
                ),
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                initialValue: _brand,
                decoration: const InputDecoration(
                  labelText: 'Bandeira',
                  prefixIcon: Icon(Icons.style),
                ),
                items: cardBrands
                    .map((b) => DropdownMenuItem(value: b, child: Text(b)))
                    .toList(),
                onChanged: (val) => setState(() => _brand = val),
                validator: (val) => val == null ? 'Selecione a bandeira' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _lastFourController,
                keyboardType: TextInputType.number,
                maxLength: 4,
                decoration: const InputDecoration(
                  labelText: '4 Últimos Dígitos',
                  hintText: '1234',
                  counterText: '',
                  prefixIcon: Icon(Icons.pin_outlined),
                ),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _limitController,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(
                  labelText: 'Limite Total (R\$)',
                  hintText: '5000,00',
                  prefixIcon: Icon(Icons.attach_money),
                ),
                validator: (val) => val == null || val.trim().isEmpty ? 'Informe o limite' : null,
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _closingDayController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Dia Fechamento',
                      ),
                      validator: (val) => val == null || val.trim().isEmpty ? 'Obrigatório' : null,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: TextFormField(
                      controller: _dueDayController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Dia Vencimento',
                      ),
                      validator: (val) => val == null || val.trim().isEmpty ? 'Obrigatório' : null,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                initialValue: _paymentAccountId,
                decoration: const InputDecoration(
                  labelText: 'Conta para Pagamento da Fatura',
                  prefixIcon: Icon(Icons.account_balance),
                ),
                items: accounts.map((acc) {
                  return DropdownMenuItem(
                    value: acc.id,
                    child: Text(acc.name),
                  );
                }).toList(),
                onChanged: (val) => setState(() => _paymentAccountId = val),
                validator: (val) => val == null ? 'Selecione a conta de pagamento' : null,
              ),
              const SizedBox(height: 32),
              ElevatedButton(
                onPressed: _submit,
                child: const Text('Salvar Cartão'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
