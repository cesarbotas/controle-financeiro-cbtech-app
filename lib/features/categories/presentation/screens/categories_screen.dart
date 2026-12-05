import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:controle_financeiro/features/transactions/application/transactions_providers.dart';
import 'package:controle_financeiro/features/categories/domain/entities/category.dart';

class CategoriesScreen extends ConsumerStatefulWidget {
  const CategoriesScreen({super.key});
  static const routeName = '/settings/categories';

  @override
  ConsumerState<CategoriesScreen> createState() => _CategoriesScreenState();
}

class _CategoriesScreenState extends ConsumerState<CategoriesScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final categories = ref.watch(categoriesNotifierProvider);
    final incomeCategories =
        categories.where((c) => c.type == TransactionType.income).toList();
    final expenseCategories =
        categories.where((c) => c.type == TransactionType.expense).toList();

    return Scaffold(
      appBar: AppBar(
        leading: const BackButton(),
        title: const Text('Categorias'),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'Receitas'),
            Tab(text: 'Despesas'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _CategoryList(
            categories: incomeCategories,
            type: TransactionType.income,
          ),
          _CategoryList(
            categories: expenseCategories,
            type: TransactionType.expense,
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddCategory(context),
        child: const Icon(Icons.add),
      ),
    );
  }

  void _showAddCategory(BuildContext context) {
    final type = _tabController.index == 0
        ? TransactionType.income
        : TransactionType.expense;
    final nameCtrl = TextEditingController();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(
          left: 24,
          right: 24,
          top: 24,
          bottom: MediaQuery.of(ctx).viewInsets.bottom + 24,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Nova Categoria de ${type == TransactionType.income ? 'Receita' : 'Despesa'}',
              style: Theme.of(ctx)
                  .textTheme
                  .titleMedium
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: nameCtrl,
              autofocus: true,
              decoration: const InputDecoration(
                labelText: 'Nome da Categoria',
                prefixIcon: Icon(Icons.label_outline),
              ),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () async {
                final name = nameCtrl.text.trim();
                if (name.isEmpty) return;
                await ref
                    .read(categoriesNotifierProvider.notifier)
                    .createCategory(name, type);
                if (ctx.mounted) Navigator.pop(ctx);
              },
              child: const Text('Salvar'),
            ),
          ],
        ),
      ),
    );
  }
}

class _CategoryList extends ConsumerWidget {
  const _CategoryList({required this.categories, required this.type});
  final List<Category> categories;
  final TransactionType type;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    if (categories.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32.0),
          child: Text(
            'Nenhuma categoria de ${type == TransactionType.income ? 'receita' : 'despesa'} cadastrada.\nToque em "+" para adicionar.',
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ),
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: categories.length,
      itemBuilder: (context, index) {
        final cat = categories[index];
        return Card(
          margin: const EdgeInsets.only(bottom: 8),
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: type == TransactionType.income
                  ? Colors.green.shade100
                  : Colors.red.shade100,
              child: Icon(
                type == TransactionType.income
                    ? Icons.savings_rounded
                    : Icons.category_rounded,
                color: type == TransactionType.income
                    ? Colors.green.shade700
                    : Colors.red.shade700,
              ),
            ),
            title: Text(cat.name),
            subtitle: cat.isDefault ? const Text('Padrão do sistema') : null,
          ),
        );
      },
    );
  }
}
