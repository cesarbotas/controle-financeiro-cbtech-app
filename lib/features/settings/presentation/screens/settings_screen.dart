import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:controle_financeiro/features/authentication/application/auth_notifier.dart';
import 'package:controle_financeiro/core/theme/theme_provider.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  static const routeName = '/settings';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final authState = ref.watch(authNotifierProvider);
    final profile = authState.profile;
    final themeMode = ref.watch(themeModeProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Configurações'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16.0),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Perfil do Usuário',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text('Nome: ${profile?.name ?? 'Não informado'}'),
                  const SizedBox(height: 4),
                  Text('ID: ${profile?.id ?? 'N/A'}',
                      style: theme.textTheme.bodySmall),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          // Aparência
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.palette_outlined,
                          color: theme.colorScheme.primary),
                      const SizedBox(width: 12),
                      Text(
                        'Aparência',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  SegmentedButton<ThemeMode>(
                    segments: const [
                      ButtonSegment(
                        value: ThemeMode.light,
                        icon: Icon(Icons.light_mode_outlined),
                        label: Text('Claro'),
                      ),
                      ButtonSegment(
                        value: ThemeMode.dark,
                        icon: Icon(Icons.dark_mode_outlined),
                        label: Text('Escuro'),
                      ),
                      ButtonSegment(
                        value: ThemeMode.system,
                        icon: Icon(Icons.brightness_auto_outlined),
                        label: Text('Auto'),
                      ),
                    ],
                    selected: {themeMode},
                    onSelectionChanged: (selection) {
                      ref
                          .read(themeModeProvider.notifier)
                          .setThemeMode(selection.first);
                    },
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          if (authState.isBiometricAvailable) ...[
            SwitchListTile(
              title: const Text('Desbloqueio por Biometria'),
              subtitle: const Text('Usar impressão digital ou Face ID ao abrir'),
              value: profile?.biometricEnabled ?? false,
              onChanged: (val) async {
                await ref
                    .read(authNotifierProvider.notifier)
                    .toggleBiometric(val);
              },
            ),
            const Divider(),
          ],
          ListTile(
            leading: const Icon(Icons.backup_outlined),
            title: const Text('Backup e Restauração'),
            subtitle: const Text('Exportar ou restaurar dados criptografados'),
            onTap: () => context.push('/backup'),
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.label_outlined),
            title: const Text('Gerenciar Categorias'),
            subtitle: const Text('Adicionar categorias de receita e despesa'),
            onTap: () => context.push('/settings/categories'),
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.lock_outline),
            title: const Text('Bloquear Aplicativo'),
            subtitle: const Text('Exigir PIN novamente'),
            onTap: () {
              ref.read(authNotifierProvider.notifier).logout();
              context.go('/login');
            },
          ),
          const Divider(),
          ListTile(
            leading: Icon(Icons.delete_forever, color: theme.colorScheme.error),
            title: Text(
              'Resetar Dados Locais',
              style: TextStyle(color: theme.colorScheme.error),
            ),
            subtitle: const Text('Apaga o perfil, PIN e dados do dispositivo'),
            onTap: () async {
              final confirm = await showDialog<bool>(
                context: context,
                builder: (ctx) => AlertDialog(
                  title: const Text('Resetar Dados?'),
                  content: const Text(
                      'Esta ação apagará todo o perfil e dados locais. Tem certeza?'),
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
                      child: const Text('Apagar Tudo'),
                    ),
                  ],
                ),
              );

              if (confirm == true) {
                await ref.read(authNotifierProvider.notifier).resetAllData();
                if (context.mounted) {
                  context.go('/welcome');
                }
              }
            },
          ),
        ],
      ),
    );
  }
}
