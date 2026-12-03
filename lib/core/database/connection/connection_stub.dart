import 'package:drift/drift.dart';

/// Opens the platform-specific database connection.
DatabaseConnection openConnection() => throw UnsupportedError(
    'Nenhuma implementação de conexão disponível para esta plataforma.');
