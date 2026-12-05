import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:googleapis/drive/v3.dart' as drive;
import 'package:http/http.dart' as http;

/// Salva o JSON do backup no dispositivo e, opcionalmente, no Google Drive.
class BackupExportService {
  static const _driveScopes = [drive.DriveApi.driveFileScope];

  // ── Salvar localmente e compartilhar ─────────────────────────────────────

  /// Grava o JSON em um arquivo temporário e abre o seletor nativo de
  /// compartilhamento (Salvar em Arquivos, E-mail, Drive, WhatsApp…).
  static Future<void> shareAsFile(String jsonContent, String fileName) async {
    if (kIsWeb) {
      throw UnsupportedError('Salvar arquivo não é suportado na versão Web.');
    }

    final dir = await getTemporaryDirectory();
    final file = File('${dir.path}/$fileName');
    await file.writeAsString(jsonContent, encoding: utf8);

    // share_plus v12 — usa SharePlus.instance.share()
    await SharePlus.instance.share(
      ShareParams(
        files: [XFile(file.path, mimeType: 'application/json')],
        subject: 'Backup Controle Financeiro',
      ),
    );
  }

  // ── Google Drive ─────────────────────────────────────────────────────────

  /// Autentica com o Google e envia o arquivo para o Drive do usuário.
  /// Retorna o nome do arquivo criado.
  static Future<String> uploadToDrive(
    String jsonContent,
    String fileName,
  ) async {
    // google_sign_in v7 usa GoogleSignIn.instance singleton
    final gsi = GoogleSignIn.instance;

    // Autentica o usuário (abre o fluxo de login se necessário)
    final account = await gsi.authenticate(
      scopeHint: _driveScopes,
    );

    // Obtém cabeçalhos OAuth para o Drive
    final headers = await account.authorizationClient.authorizationHeaders(
      _driveScopes,
      promptIfNecessary: true,
    );
    if (headers == null) throw Exception('Autorização do Google Drive negada.');

    final client = _AuthenticatedClient(headers);
    final driveApi = drive.DriveApi(client);

    final bytes = utf8.encode(jsonContent);
    final media = drive.Media(
      Stream.value(bytes),
      bytes.length,
      contentType: 'application/json',
    );

    final driveFile = drive.File()
      ..name = fileName
      ..mimeType = 'application/json'
      ..parents = ['root'];

    await driveApi.files.create(driveFile, uploadMedia: media);
    client.close();
    return fileName;
  }

  /// Faz logout do Google.
  static Future<void> googleSignOut() async {
    await GoogleSignIn.instance.signOut();
  }

  /// Retorna o e-mail da conta Google conectada, ou null se não autenticado.
  static Future<String?> googleAccountEmail() async {
    try {
      // Tenta autenticação silenciosa — não mostra UI
      final account = await GoogleSignIn.instance.authenticate(
        scopeHint: _driveScopes,
      );
      return account.email;
    } catch (_) {
      return null;
    }
  }
}

// ── Cliente HTTP autenticado ──────────────────────────────────────────────

class _AuthenticatedClient extends http.BaseClient {
  final Map<String, String> _headers;
  final http.Client _inner = http.Client();

  _AuthenticatedClient(this._headers);

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) {
    request.headers.addAll(_headers);
    return _inner.send(request);
  }

  @override
  void close() {
    _inner.close();
    super.close();
  }
}
