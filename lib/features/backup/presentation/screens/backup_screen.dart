import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:controle_financeiro/features/authentication/application/auth_notifier.dart';
import 'package:controle_financeiro/features/backup/data/services/backup_service.dart';

class BackupScreen extends ConsumerStatefulWidget {
  const BackupScreen({super.key});

  static const routeName = '/backup';

  @override
  ConsumerState<BackupScreen> createState() => _BackupScreenState();
}

class _BackupScreenState extends ConsumerState<BackupScreen> {
  final _passwordController = TextEditingController();
  final _restoreController = TextEditingController();
  String? _statusMessage;
  bool _isLoading = false;

  @override
  void dispose() {
    _passwordController.dispose();
    _restoreController.dispose();
    super.dispose();
  }

  Future<void> _exportBackup() async {
    setState(() {
      _isLoading = true;
      _statusMessage = null;
    });

    final password = _passwordController.text.trim();
    if (password.isEmpty) {
      setState(() {
        _isLoading = false;
        _statusMessage = 'Informe uma senha para proteger o backup';
      });
      return;
    }

    try {
      final db = ref.read(databaseProvider);
      final service = BackupService(db);
      final jsonStr = await service.exportToJsonString(password: password);

      setState(() {
        _isLoading = false;
        _statusMessage = 'Backup gerado com sucesso! (Tamanho: ${jsonStr.length} chars)\n\nCopie o texto JSON gerado para salvar com segurança.';
        _restoreController.text = jsonStr;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
        _statusMessage = 'Erro ao gerar backup: $e';
      });
    }
  }

  Future<void> _restoreBackup() async {
    setState(() {
      _isLoading = true;
      _statusMessage = null;
    });

    final password = _passwordController.text.trim();
    final jsonStr = _restoreController.text.trim();

    if (password.isEmpty || jsonStr.isEmpty) {
      setState(() {
        _isLoading = false;
        _statusMessage = 'Informe a senha e o conteúdo JSON do backup';
      });
      return;
    }

    try {
      final db = ref.read(databaseProvider);
      final service = BackupService(db);
      final success = await service.restoreFromJsonString(jsonStr, password: password);

      setState(() {
        _isLoading = false;
        _statusMessage = success
            ? 'Dados restaurados com sucesso!'
            : 'Falha ao restaurar dados. Senha incorreta ou arquivo inválido.';
      });

      if (success) {
        await ref.read(authNotifierProvider.notifier).checkInitialStatus();
      }
    } catch (e) {
      setState(() {
        _isLoading = false;
        _statusMessage = 'Erro ao restaurar: $e';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        leading: const BackButton(),
        title: const Text('Backup e Restauração'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20.0),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Segurança dos Dados',
                    style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'O backup é 100% local e protegido por criptografia de senha. Guarde o código JSON exportado em local seguro fora do dispositivo.',
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          TextField(
            controller: _passwordController,
            obscureText: true,
            decoration: const InputDecoration(
              labelText: 'Senha do Backup',
              prefixIcon: Icon(Icons.lock_outline),
            ),
          ),
          const SizedBox(height: 20),
          ElevatedButton.icon(
            onPressed: _isLoading ? null : _exportBackup,
            icon: const Icon(Icons.upload),
            label: const Text('Exportar Backup'),
          ),
          const SizedBox(height: 20),
          TextField(
            controller: _restoreController,
            maxLines: 5,
            decoration: const InputDecoration(
              labelText: 'Conteúdo JSON do Backup para Restaurar',
              hintText: 'Cole aqui o texto do backup exportado',
            ),
          ),
          const SizedBox(height: 20),
          OutlinedButton.icon(
            onPressed: _isLoading ? null : _restoreBackup,
            icon: const Icon(Icons.download),
            label: const Text('Restaurar Backup'),
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 16),
            ),
          ),
          if (_statusMessage != null) ...[
            const SizedBox(height: 24),
            Card(
              color: theme.colorScheme.surfaceContainerHighest,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Text(_statusMessage!),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
