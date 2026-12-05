import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:controle_financeiro/features/authentication/application/auth_notifier.dart';
import 'package:controle_financeiro/features/backup/data/services/backup_service.dart';
import 'package:controle_financeiro/features/backup/data/services/backup_export_service.dart';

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
  bool _isError = false;
  bool _isLoading = false;
  String? _driveEmail;

  @override
  void initState() {
    super.initState();
    _loadDriveEmail();
  }

  Future<void> _loadDriveEmail() async {
    if (kIsWeb) return;
    final email = await BackupExportService.googleAccountEmail();
    if (mounted) setState(() => _driveEmail = email);
  }

  @override
  void dispose() {
    _passwordController.dispose();
    _restoreController.dispose();
    super.dispose();
  }

  String _buildFileName() {
    final now = DateFormat('yyyyMMdd_HHmm').format(DateTime.now());
    return 'controle_financeiro_backup_$now.json';
  }

  Future<String?> _generateJson() async {
    final password = _passwordController.text.trim();
    if (password.isEmpty) {
      _setStatus('Informe uma senha para proteger o backup.', error: true);
      return null;
    }
    final db = ref.read(databaseProvider);
    final service = BackupService(db);
    return service.exportToJsonString(password: password);
  }

  void _setStatus(String msg, {bool error = false}) {
    setState(() {
      _statusMessage = msg;
      _isError = error;
      _isLoading = false;
    });
  }

  // ── Exportar: compartilhar como arquivo ──────────────────────────────────

  Future<void> _exportShare() async {
    setState(() {
      _isLoading = true;
      _statusMessage = null;
    });
    try {
      final json = await _generateJson();
      if (json == null) return;
      await BackupExportService.shareAsFile(json, _buildFileName());
      _setStatus('Arquivo gerado. Use o menu de compartilhamento para salvar.');
    } catch (e) {
      _setStatus('Erro ao exportar: $e', error: true);
    }
  }

  // ── Exportar: salvar no Google Drive ─────────────────────────────────────

  Future<void> _exportDrive() async {
    setState(() {
      _isLoading = true;
      _statusMessage = null;
    });
    try {
      final json = await _generateJson();
      if (json == null) return;
      final fileName = _buildFileName();
      await BackupExportService.uploadToDrive(json, fileName);
      final email = await BackupExportService.googleAccountEmail();
      if (mounted) setState(() => _driveEmail = email);
      _setStatus('Backup enviado para o Google Drive ($email) como "$fileName".');
    } catch (e) {
      _setStatus('Erro ao enviar para o Drive: $e', error: true);
    }
  }

  // ── Restaurar ────────────────────────────────────────────────────────────

  Future<void> _restoreBackup() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Restaurar Backup?'),
        content: const Text(
            'Todos os dados atuais serão apagados e substituídos pelo backup. '
            'Esta ação não pode ser desfeita.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: TextButton.styleFrom(
              foregroundColor: Theme.of(ctx).colorScheme.error,
            ),
            child: const Text('Restaurar'),
          ),
        ],
      ),
    );
    if (confirm != true) return;

    setState(() {
      _isLoading = true;
      _statusMessage = null;
    });

    final password = _passwordController.text.trim();
    final jsonStr = _restoreController.text.trim();

    if (password.isEmpty || jsonStr.isEmpty) {
      _setStatus('Informe a senha e cole o conteúdo JSON do backup.', error: true);
      return;
    }

    try {
      final db = ref.read(databaseProvider);
      final service = BackupService(db);
      final success =
          await service.restoreFromJsonString(jsonStr, password: password);
      if (success) {
        _setStatus('Dados restaurados com sucesso!');
        await ref.read(authNotifierProvider.notifier).checkInitialStatus();
      } else {
        _setStatus('Falha: senha incorreta ou arquivo inválido.', error: true);
      }
    } catch (e) {
      _setStatus('Erro ao restaurar: $e', error: true);
    }
  }

  // ── UI ───────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isAndroid = !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

    return Scaffold(
      appBar: AppBar(
        leading: const BackButton(),
        title: const Text('Backup e Restauração'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          // Aviso
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.shield_outlined,
                          color: theme.colorScheme.primary),
                      const SizedBox(width: 8),
                      Text(
                        'Seus dados são 100% locais',
                        style: theme.textTheme.titleSmall
                            ?.copyWith(fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'O backup é protegido por senha (SHA-256). '
                    'Guarde o arquivo em local seguro — sem a senha não '
                    'é possível restaurar.',
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),

          // Senha
          TextField(
            controller: _passwordController,
            obscureText: true,
            decoration: const InputDecoration(
              labelText: 'Senha do Backup',
              prefixIcon: Icon(Icons.lock_outline),
            ),
          ),
          const SizedBox(height: 20),

          // ── Exportar ──────────────────────────────────────────────────
          Text(
            'Exportar Backup',
            style:
                theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),

          // Compartilhar / Salvar em Arquivos
          ElevatedButton.icon(
            onPressed: _isLoading || kIsWeb ? null : _exportShare,
            icon: const Icon(Icons.share_outlined),
            label: Text(
              defaultTargetPlatform == TargetPlatform.iOS
                  ? 'Salvar em Arquivos / Compartilhar'
                  : 'Salvar no Dispositivo / Compartilhar',
            ),
          ),
          if (kIsWeb)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(
                'Salvar arquivo não está disponível na versão Web.',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ),

          // Google Drive — apenas Android (na web google_sign_in funciona
          // diferente e requer configuração OAuth web; iOS requer plist)
          if (isAndroid) ...[
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: _isLoading ? null : _exportDrive,
              icon: const Icon(Icons.add_to_drive_outlined),
              label: Text(
                _driveEmail != null
                    ? 'Enviar para o Drive ($_driveEmail)'
                    : 'Enviar para o Google Drive',
              ),
            ),
            if (_driveEmail != null)
              TextButton(
                onPressed: () async {
                  await BackupExportService.googleSignOut();
                  if (mounted) setState(() => _driveEmail = null);
                },
                child: const Text('Desconectar conta Google'),
              ),
          ],

          const SizedBox(height: 28),
          const Divider(),
          const SizedBox(height: 20),

          // ── Restaurar ─────────────────────────────────────────────────
          Text(
            'Restaurar Backup',
            style:
                theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _restoreController,
            maxLines: 6,
            decoration: const InputDecoration(
              labelText: 'Conteúdo JSON do backup',
              hintText: 'Cole aqui o texto do backup exportado',
              alignLabelWithHint: true,
            ),
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: _isLoading ? null : _restoreBackup,
            icon: const Icon(Icons.restore_outlined),
            label: const Text('Restaurar Dados'),
            style: OutlinedButton.styleFrom(
              foregroundColor: theme.colorScheme.error,
              side: BorderSide(color: theme.colorScheme.error),
              padding: const EdgeInsets.symmetric(vertical: 16),
            ),
          ),

          // Status
          if (_isLoading) ...[
            const SizedBox(height: 24),
            const Center(child: CircularProgressIndicator()),
          ],
          if (_statusMessage != null && !_isLoading) ...[
            const SizedBox(height: 20),
            Card(
              color: _isError
                  ? theme.colorScheme.errorContainer
                  : theme.colorScheme.secondaryContainer,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Text(
                  _statusMessage!,
                  style: TextStyle(
                    color: _isError
                        ? theme.colorScheme.onErrorContainer
                        : theme.colorScheme.onSecondaryContainer,
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
