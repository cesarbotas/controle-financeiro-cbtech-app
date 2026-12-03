import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:controle_financeiro/core/utils/currency_formatter.dart';
import 'package:controle_financeiro/features/accounts/application/accounts_providers.dart';
import 'package:controle_financeiro/features/accounts/domain/entities/account.dart';

class TransferScreen extends ConsumerStatefulWidget {
  const TransferScreen({super.key});

  static const routeName = '/accounts/transfer';

  @override
  ConsumerState<TransferScreen> createState() => _TransferScreenState();
}

class _TransferScreenState extends ConsumerState<TransferScreen> {
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();
  final _descriptionController = TextEditingController();

  String? _fromAccountId;
  String? _toAccountId;
  final DateTime _selectedDate = DateTime.now();
  String? _errorMessage;

  @override
  void dispose() {
    _amountController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() => _errorMessage = null);
    if (_formKey.currentState?.validate() ?? false) {
      if (_fromAccountId == null || _toAccountId == null) {
        setState(() => _errorMessage = 'Selecione a conta de origem e destino');
        return;
      }
      if (_fromAccountId == _toAccountId) {
        setState(() => _errorMessage = 'A conta de origem e destino não podem ser iguais');
        return;
      }

      final amount = CurrencyFormatter.parseToCentavos(_amountController.text);
      if (amount <= 0) {
        setState(() => _errorMessage = 'O valor deve ser maior que zero');
        return;
      }

      final success = await ref.read(accountsNotifierProvider.notifier).transfer(
            fromAccountId: _fromAccountId!,
            toAccountId: _toAccountId!,
            amount: amount,
            date: _selectedDate,
            description: _descriptionController.text.trim().isEmpty
                ? null
                : _descriptionController.text.trim(),
          );

      if (success) {
        if (mounted) context.pop();
      } else {
        setState(() => _errorMessage = 'Erro ao realizar transferência');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final accountsState = ref.watch(accountsNotifierProvider);
    final activeAccounts = accountsState.accounts
        .where((a) => a.status == AccountStatus.active)
        .toList();

    return Scaffold(
      appBar: AppBar(
        leading: const BackButton(),
        title: const Text('Transferência entre Contas'),
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(20.0),
            children: [
              DropdownButtonFormField<String>(
                initialValue: _fromAccountId,
                decoration: const InputDecoration(
                  labelText: 'Conta de Origem (Saída)',
                  prefixIcon: Icon(Icons.arrow_upward, color: Colors.red),
                ),
                items: activeAccounts.map((account) {
                  return DropdownMenuItem(
                    value: account.id,
                    child: Text('${account.name} (${CurrencyFormatter.format(account.currentBalance)})'),
                  );
                }).toList(),
                onChanged: (val) => setState(() => _fromAccountId = val),
                validator: (val) => val == null ? 'Selecione a origem' : null,
              ),
              const SizedBox(height: 20),
              DropdownButtonFormField<String>(
                initialValue: _toAccountId,
                decoration: const InputDecoration(
                  labelText: 'Conta de Destino (Entrada)',
                  prefixIcon: Icon(Icons.arrow_downward, color: Colors.green),
                ),
                items: activeAccounts.map((account) {
                  return DropdownMenuItem(
                    value: account.id,
                    child: Text('${account.name} (${CurrencyFormatter.format(account.currentBalance)})'),
                  );
                }).toList(),
                onChanged: (val) => setState(() => _toAccountId = val),
                validator: (val) => val == null ? 'Selecione o destino' : null,
              ),
              const SizedBox(height: 20),
              TextFormField(
                controller: _amountController,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(
                  labelText: 'Valor da Transferência (R\$)',
                  hintText: '0,00',
                  prefixIcon: Icon(Icons.attach_money),
                ),
                validator: (val) => val == null || val.trim().isEmpty ? 'Informe o valor' : null,
              ),
              const SizedBox(height: 20),
              TextFormField(
                controller: _descriptionController,
                decoration: const InputDecoration(
                  labelText: 'Descrição (Opcional)',
                  hintText: 'Ex: PIX para poupança',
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
                child: const Text('Confirmar Transferência'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
