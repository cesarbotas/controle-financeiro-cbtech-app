import 'package:intl/intl.dart';

class CurrencyFormatter {
  static final NumberFormat _brlFormat = NumberFormat.currency(
    locale: 'pt_BR',
    symbol: 'R\$',
    decimalDigits: 2,
  );

  static String format(num centavos) {
    // centavos to real
    final reais = centavos / 100.0;
    return _brlFormat.format(reais);
  }

  static int parseToCentavos(String text) {
    final cleaned = text
        .replaceAll('R\$', '')
        .replaceAll('.', '')
        .replaceAll(',', '.')
        .trim();
    final parsed = double.tryParse(cleaned) ?? 0.0;
    return (parsed * 100).round();
  }

  /// Converte centavos para string editável sem símbolo, ex: 1234 → "12,34".
  static String formatRaw(int centavos) {
    final reais = centavos / 100.0;
    return NumberFormat('#,##0.00', 'pt_BR').format(reais);
  }
}
