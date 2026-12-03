import 'package:drift/drift.dart';
import 'package:drift/web.dart' as drift_web;

/// On the web, the database is backed by sql.js (loaded in index.html) and
/// persisted in IndexedDB (with a local storage fallback).
DatabaseConnection openConnection() {
  return DatabaseConnection(
    LazyDatabase(() async {
      final storage = await drift_web.DriftWebStorage
          .indexedDbIfSupported('controle_financeiro');
      return drift_web.WebDatabase.withStorage(storage);
    }),
  );
}
