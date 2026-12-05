import 'package:intl/intl.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:controle_financeiro/core/utils/currency_formatter.dart';
import 'package:controle_financeiro/features/transactions/application/transactions_providers.dart';
import 'package:controle_financeiro/features/transactions/domain/entities/transaction_entity.dart';
import 'package:controle_financeiro/features/categories/domain/entities/category.dart';
import 'package:controle_financeiro/features/accounts/application/accounts_providers.dart';
import 'package:controle_financeiro/features/accounts/domain/entities/account.dart';

class TransactionFormScreen extends ConsumerStatefulWidget {
  const TransactionFormScreen({super.key, this.initialType, this.transaction});

  /// Passada pelo router quando se trata de uma nova transação via FAB/shortcut.
  final TransactionType? initialType;

  /// Passada pelo router quando se trata de uma edição.
  final TransactionEntity? transaction;

  static const routeName = '/transactions/form';

  @override
  ConsumerState<TransactionFormScreen> createState() =>
      _TransactionFormScreenState();
}

class _TransactionFormScreenState extends ConsumerState<TransactionFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _descriptionController = TextEditingController();
  final _amountController = TextEditingController();
  final _notesController = TextEditingController();

  late TransactionType _type;
  late TransactionStatus _status;
  late ExpenseType _expenseType;
  String? _accountId;
  String? _categoryId;
  DateTime _competenceDate = DateTime.now();

  bool get _isEditing => widget.transaction != null;

  @override
  void initState() {
    super.initState();

    final tx = widget.transaction;
    if (tx != null) {
      // Edição: pré-popular com os dados existentes.
      _type = tx.type;
      _status = tx.status;
      _expenseType = tx.expenseType ?? ExpenseType.variable;
      _competenceDate = tx.competenceDate;
      _accountId = tx.accountId;
      _categoryId = tx.categoryId;
      _descriptionController.text = tx.description;
      _amountController.text =
          CurrencyFormatter.formatRaw(tx.amount);
      _notesController.text = tx.notes ?? '';
    } else {
      // Nova transação.
      _type = widget.initialType ?? TransactionType.expense;
      _status = TransactionStatus.paid;
      _expenseType = ExpenseType.variable;
    }
  }

  @override
  void dispose() {
    _descriptionController.dispose();
    _amountController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _competenceDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null) setState(() => _competenceDate = picked);
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    if (_accountId == null || _categoryId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Selecione a conta e a categoria')),
      );
      return;
    }

    final amount = CurrencyFormatter.parseToCentavos(_amountController.text);
    if (amount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Informe um valor válido')),
      );
      return;
    }

    final notifier = ref.read(transactionsNotifierProvider.notifier);

    if (_isEditing) {
      await notifier.updateTransaction(
        transaction: widget.transaction!,
        accountId: _accountId!,
        categoryId: _categoryId!,
        type: _type,
        amount: amount,
        description: _descriptionController.text.trim(),
        status: _status,
        expenseType: _type == TransactionType.expense ? _expenseType : null,
        competenceDate: _competenceDate,
        notes: _notesController.text.trim().isEmpty
            ? null
            : _notesController.text.trim(),
      );
    } else {
      await notifier.createTransaction(
        accountId: _accountId!,
        categoryId: _categoryId!,
        type: _type,
        amount: amount,
        description: _descriptionController.text.trim(),
        competenceDate: _competenceDate,
        status: _status,
        expenseType: _type == TransactionType.expense ? _expenseType : null,
        notes: _notesController.text.trim().isEmpty
            ? null
            : _notesController.text.trim(),
      );
    }

    if (mounted) context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final accounts = ref
        .watch(accountsNotifierProvider)
        .accounts
        .where((a) => a.status == AccountStatus.active)
        .toList();
    final categories = ref
        .watch(categoriesNotifierProvider)
        .where((c) => c.type == _type)
        .toList();

    return Scaffold(
      appBar: AppBar(
        leading: const BackButton(),
        title: Text(
          _isEditing
              ? 'Editar ${_type == TransactionType.income ? 'Receita' : 'Despesa'}'
              : (_type == TransactionType.income
                  ? 'Nova Receita'
                  : 'Nova Despesa'),
        ),
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(20.0),
            children: [
              SegmentedButton<TransactionType>(
                segments: const [
                  ButtonSegment(
                    value: TransactionType.expense,
                    label: Text('Despesa'),
                    icon: Icon(Icons.arrow_upward, color: Colors.red),
                  ),
                  ButtonSegment(
                    value: TransactionType.income,
                    label: Text('Receita'),
                    icon: Icon(Icons.arrow_downward, color: Colors.green),
                  ),
                ],
                selected: {_type},
                onSelectionChanged: (val) {
                  setState(() {
                    _type = val.first;
                    _categoryId = null;
                  });
                },
              ),
              const SizedBox(height: 20),
              TextFormField(
                controller: _descriptionController,
                decoration: const InputDecoration(
                  labelText: 'Descrição',
                  hintText: 'Ex: Supermercado, Salário',
                  prefixIcon: Icon(Icons.description_outlined),
                ),
                validator: (val) =>
                    val == null || val.trim().isEmpty
                        ? 'Informe a descrição'
                        : null,
              ),
              const SizedBox(height: 16),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.calendar_today_outlined),
                title: const Text('Data de Lançamento'),
                subtitle: Text(DateFormat('dd/MM/yyyy').format(_competenceDate)),
                trailing: const Icon(Icons.chevron_right),
                onTap: _pickDate,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                  side: BorderSide(color: Theme.of(context).colorScheme.outline),
                ),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _amountController,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(
                  labelText: 'Valor (R\$)',
                  hintText: '0,00',
                  prefixIcon: Icon(Icons.attach_money),
                ),
                validator: (val) =>
                    val == null || val.trim().isEmpty
                        ? 'Informe o valor'
                        : null,
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                initialValue: _accountId,
                decoration: const InputDecoration(
                  labelText: 'Conta',
                  prefixIcon:
                      Icon(Icons.account_balance_wallet_outlined),
                ),
                items: accounts.map((acc) {
                  return DropdownMenuItem(
                    value: acc.id,
                    child: Text(
                      '${acc.name} (${CurrencyFormatter.format(acc.currentBalance)})',
                    ),
                  );
                }).toList(),
                onChanged: (val) => setState(() => _accountId = val),
                validator: (val) =>
                    val == null ? 'Selecione a conta' : null,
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
                validator: (val) =>
                    val == null ? 'Selecione a categoria' : null,
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<TransactionStatus>(
                initialValue: _status,
                decoration: const InputDecoration(
                  labelText: 'Status',
                  prefixIcon: Icon(Icons.check_circle_outline),
                ),
                items: const [
                  DropdownMenuItem(
                    value: TransactionStatus.paid,
                    child: Text('Pago / Recebido'),
                  ),
                  DropdownMenuItem(
                    value: TransactionStatus.pending,
                    child: Text('Pendente'),
                  ),
                ],
                onChanged: (val) {
                  if (val != null) setState(() => _status = val);
                },
              ),
              if (_type == TransactionType.expense) ...[
                const SizedBox(height: 16),
                DropdownButtonFormField<ExpenseType>(
                  initialValue: _expenseType,
                  decoration: const InputDecoration(
                    labelText: 'Tipo de Despesa',
                    prefixIcon: Icon(Icons.pie_chart_outline),
                  ),
                  items: const [
                    DropdownMenuItem(
                      value: ExpenseType.variable,
                      child: Text('Variável'),
                    ),
                    DropdownMenuItem(
                      value: ExpenseType.fixed,
                      child: Text('Fixa'),
                    ),
                  ],
                  onChanged: (val) {
                    if (val != null) setState(() => _expenseType = val);
                  },
                ),
              ],
              const SizedBox(height: 16),
              TextFormField(
                controller: _notesController,
                maxLines: 2,
                decoration: const InputDecoration(
                  labelText: 'Observações (Opcional)',
                  prefixIcon: Icon(Icons.note_outlined),
                ),
              ),
              const SizedBox(height: 32),
              ElevatedButton(
                onPressed: _submit,
                child: Text(
                    _isEditing ? 'Salvar Alterações' : 'Salvar Movimentação'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
