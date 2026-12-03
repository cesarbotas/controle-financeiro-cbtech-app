import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:controle_financeiro/core/utils/currency_formatter.dart';
import 'package:controle_financeiro/features/accounts/application/accounts_providers.dart';
import 'package:controle_financeiro/features/accounts/domain/entities/account.dart';

class AccountFormScreen extends ConsumerStatefulWidget {
  const AccountFormScreen({super.key, this.account});

  static const routeName = '/accounts/form';
  final Account? account;

  @override
  ConsumerState<AccountFormScreen> createState() => _AccountFormScreenState();
}

class _AccountFormScreenState extends ConsumerState<AccountFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _institutionController;
  late final TextEditingController _balanceController;
  late final TextEditingController _notesController;
  late AccountType _selectedType;

  bool get _isEditing => widget.account != null;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.account?.name ?? '');
    _institutionController =
        TextEditingController(text: widget.account?.institution ?? '');
    _balanceController = TextEditingController(
      text: widget.account != null
          ? (widget.account!.initialBalance / 100).toStringAsFixed(2).replaceAll('.', ',')
          : '',
    );
    _notesController = TextEditingController(text: widget.account?.notes ?? '');
    _selectedType = widget.account?.type ?? AccountType.checking;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _institutionController.dispose();
    _balanceController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_formKey.currentState?.validate() ?? false) {
      final name = _nameController.text.trim();
      final institution = _institutionController.text.trim();
      final balanceCentavos = CurrencyFormatter.parseToCentavos(_balanceController.text);
      final notes = _notesController.text.trim();

      if (_isEditing) {
        final updated = widget.account!.copyWith(
          name: name,
          type: _selectedType,
          institution: institution.isEmpty ? null : institution,
          notes: notes.isEmpty ? null : notes,
        );
        await ref.read(accountsNotifierProvider.notifier).updateAccount(updated);
      } else {
        await ref.read(accountsNotifierProvider.notifier).createAccount(
              name: name,
              type: _selectedType,
              institution: institution.isEmpty ? null : institution,
              initialBalance: balanceCentavos,
              notes: notes.isEmpty ? null : notes,
            );
      }

      if (mounted) {
        context.pop();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: const BackButton(),
        title: Text(_isEditing ? 'Editar Conta' : 'Nova Conta'),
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
                  labelText: 'Nome da Conta',
                  hintText: 'Ex: Carteira, Nubank, Itaú',
                  prefixIcon: Icon(Icons.account_balance_wallet_outlined),
                ),
                validator: (value) =>
                    value == null || value.trim().isEmpty ? 'Informe o nome' : null,
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<AccountType>(
                initialValue: _selectedType,
                decoration: const InputDecoration(
                  labelText: 'Tipo de Conta',
                  prefixIcon: Icon(Icons.category_outlined),
                ),
                items: AccountType.values.map((type) {
                  return DropdownMenuItem(
                    value: type,
                    child: Text(Account.typeToString(type)),
                  );
                }).toList(),
                onChanged: (val) {
                  if (val != null) setState(() => _selectedType = val);
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _institutionController,
                decoration: const InputDecoration(
                  labelText: 'Instituição Financeira (Opcional)',
                  hintText: 'Ex: Nubank, Banco do Brasil',
                  prefixIcon: Icon(Icons.business_outlined),
                ),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _balanceController,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                enabled: !_isEditing,
                decoration: InputDecoration(
                  labelText: _isEditing ? 'Saldo Atual (Não editável)' : 'Saldo Inicial (R\$)',
                  hintText: '0,00',
                  prefixIcon: const Icon(Icons.attach_money),
                ),
                validator: (value) {
                  if (!_isEditing && (value == null || value.trim().isEmpty)) {
                    return 'Informe o saldo inicial';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _notesController,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Observações (Opcional)',
                  prefixIcon: Icon(Icons.note_outlined),
                ),
              ),
              const SizedBox(height: 32),
              ElevatedButton(
                onPressed: _submit,
                child: Text(_isEditing ? 'Salvar Alterações' : 'Criar Conta'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
