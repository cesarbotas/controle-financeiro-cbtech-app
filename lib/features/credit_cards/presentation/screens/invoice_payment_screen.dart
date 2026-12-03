import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:controle_financeiro/core/utils/currency_formatter.dart';
import 'package:controle_financeiro/features/accounts/application/accounts_providers.dart';
import 'package:controle_financeiro/features/accounts/domain/entities/account.dart';
import 'package:controle_financeiro/features/credit_cards/application/credit_cards_providers.dart';
import 'package:controle_financeiro/features/credit_cards/domain/entities/invoice.dart';

class InvoicePaymentScreen extends ConsumerStatefulWidget {
  const InvoicePaymentScreen({super.key, required this.invoice});

  static const routeName = '/credit-cards/pay-invoice';
  final Invoice invoice;

  @override
  ConsumerState<InvoicePaymentScreen> createState() => _InvoicePaymentScreenState();
}

class _InvoicePaymentScreenState extends ConsumerState<InvoicePaymentScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _amountController;
  String? _accountId;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    final remaining = widget.invoice.totalAmount - widget.invoice.paidAmount;
    _amountController = TextEditingController(
      text: (remaining / 100).toStringAsFixed(2).replaceAll('.', ','),
    );
  }

  @override
  void dispose() {
    _amountController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() => _errorMessage = null);
    if (_formKey.currentState?.validate() ?? false) {
      if (_accountId == null) {
        setState(() => _errorMessage = 'Selecione a conta para pagamento');
        return;
      }

      final amount = CurrencyFormatter.parseToCentavos(_amountController.text);
      final remaining = widget.invoice.totalAmount - widget.invoice.paidAmount;

      if (amount <= 0) {
        setState(() => _errorMessage = 'Informe um valor válido');
        return;
      }
      if (amount > remaining) {
        setState(() => _errorMessage = 'O valor excede o saldo pendente da fatura');
        return;
      }

      try {
        await ref.read(creditCardsNotifierProvider.notifier).payInvoice(
              invoiceId: widget.invoice.id,
              accountId: _accountId!,
              amount: amount,
            );

        if (mounted) context.pop();
      } catch (e) {
        setState(() => _errorMessage = e.toString());
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final accounts = ref.watch(accountsNotifierProvider).accounts
        .where((a) => a.status == AccountStatus.active)
        .toList();

    final remaining = widget.invoice.totalAmount - widget.invoice.paidAmount;

    return Scaffold(
      appBar: AppBar(
        leading: const BackButton(),
        title: const Text('Pagamento de Fatura'),
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(20.0),
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Valor Total da Fatura: ${CurrencyFormatter.format(widget.invoice.totalAmount)}'),
                      const SizedBox(height: 8),
                      Text(
                        'Valor Pendente: ${CurrencyFormatter.format(remaining)}',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: Colors.red.shade700,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),
              DropdownButtonFormField<String>(
                initialValue: _accountId,
                decoration: const InputDecoration(
                  labelText: 'Conta Bancária (Origem do Pagamento)',
                  prefixIcon: Icon(Icons.account_balance),
                ),
                items: accounts.map((acc) {
                  return DropdownMenuItem(
                    value: acc.id,
                    child: Text('${acc.name} (${CurrencyFormatter.format(acc.currentBalance)})'),
                  );
                }).toList(),
                onChanged: (val) => setState(() => _accountId = val),
                validator: (val) => val == null ? 'Selecione a conta' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _amountController,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(
                  labelText: 'Valor do Pagamento (R\$)',
                  prefixIcon: Icon(Icons.attach_money),
                ),
                validator: (val) => val == null || val.trim().isEmpty ? 'Informe o valor' : null,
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
                child: const Text('Confirmar Pagamento'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
