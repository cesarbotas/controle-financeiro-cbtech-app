import 'package:flutter/material.dart';

/// Ícones bonitos por categoria, escolhidos a partir do nome.
class CategoryIcon {
  final IconData icon;
  final Color color;

  const CategoryIcon(this.icon, this.color);

  static const _map = <String, CategoryIcon>{
    'aliment': CategoryIcon(Icons.restaurant_rounded, Color(0xFFEF4444)),
    'mercado': CategoryIcon(Icons.shopping_basket_rounded, Color(0xFFF59E0B)),
    'supermer': CategoryIcon(Icons.shopping_cart_rounded, Color(0xFFF59E0B)),
    'restaur': CategoryIcon(Icons.fastfood_rounded, Color(0xFFEF4444)),
    'delivery': CategoryIcon(Icons.delivery_dining_rounded, Color(0xFFEF4444)),
    'padaria': CategoryIcon(Icons.bakery_dining_rounded, Color(0xFFD97706)),
    'transport': CategoryIcon(Icons.directions_car_rounded, Color(0xFF3B82F6)),
    'combust': CategoryIcon(Icons.local_gas_station_rounded, Color(0xFFF97316)),
    'gasolina': CategoryIcon(Icons.local_gas_station_rounded, Color(0xFFF97316)),
    'uber': CategoryIcon(Icons.local_taxi_rounded, Color(0xFF3B82F6)),
    'moradia': CategoryIcon(Icons.home_rounded, Color(0xFF8B5CF6)),
    'casa': CategoryIcon(Icons.home_rounded, Color(0xFF8B5CF6)),
    'aluguel': CategoryIcon(Icons.apartment_rounded, Color(0xFF8B5CF6)),
    'condomi': CategoryIcon(Icons.apartment_rounded, Color(0xFF8B5CF6)),
    'saude': CategoryIcon(Icons.favorite_rounded, Color(0xFFEC4899)),
    'farmacia': CategoryIcon(Icons.medical_services_rounded, Color(0xFFEC4899)),
    'medico': CategoryIcon(Icons.medical_services_rounded, Color(0xFFEC4899)),
    'lazer': CategoryIcon(Icons.sports_esports_rounded, Color(0xFF06B6D4)),
    'entreten': CategoryIcon(Icons.movie_rounded, Color(0xFF06B6D4)),
    'cinema': CategoryIcon(Icons.movie_rounded, Color(0xFF06B6D4)),
    'viagem': CategoryIcon(Icons.flight_takeoff_rounded, Color(0xFF0EA5E9)),
    'educacao': CategoryIcon(Icons.school_rounded, Color(0xFF22C55E)),
    'curso': CategoryIcon(Icons.school_rounded, Color(0xFF22C55E)),
    'livro': CategoryIcon(Icons.menu_book_rounded, Color(0xFF22C55E)),
    'salario': CategoryIcon(Icons.work_rounded, Color(0xFF10B981)),
    'renda': CategoryIcon(Icons.trending_up_rounded, Color(0xFF10B981)),
    'investim': CategoryIcon(Icons.savings_rounded, Color(0xFF10B981)),
    'tecnolog': CategoryIcon(Icons.computer_rounded, Color(0xFF6366F1)),
    'assinatura': CategoryIcon(Icons.subscriptions_rounded, Color(0xFF8B5CF6)),
    'streaming': CategoryIcon(Icons.smart_display_rounded, Color(0xFF8B5CF6)),
    'pet': CategoryIcon(Icons.pets_rounded, Color(0xFFD946EF)),
    'roupa': CategoryIcon(Icons.checkroom_rounded, Color(0xFFF43F5E)),
    'beleid': CategoryIcon(Icons.checkroom_rounded, Color(0xFFF43F5E)),
    'presente': CategoryIcon(Icons.redeem_rounded, Color(0xFFEC4899)),
    'imposto': CategoryIcon(Icons.receipt_long_rounded, Color(0xFF64748B)),
    'taxa': CategoryIcon(Icons.receipt_long_rounded, Color(0xFF64748B)),
    'cartao': CategoryIcon(Icons.credit_card_rounded, Color(0xFF6366F1)),
    'banco': CategoryIcon(Icons.account_balance_rounded, Color(0xFF0F766E)),
    'agua': CategoryIcon(Icons.water_drop_rounded, Color(0xFF0EA5E9)),
    'luz': CategoryIcon(Icons.bolt_rounded, Color(0xFFFACC15)),
    'energia': CategoryIcon(Icons.bolt_rounded, Color(0xFFFACC15)),
    'telefone': CategoryIcon(Icons.phone_iphone_rounded, Color(0xFF3B82F6)),
    'internet': CategoryIcon(Icons.wifi_rounded, Color(0xFF3B82F6)),
  };

  /// Busca o ícone apropriado para o nome da categoria.
  static CategoryIcon forCategory(String? name, {bool income = false}) {
    if (name == null || name.isEmpty) {
      return CategoryIcon(
        income ? Icons.savings_rounded : Icons.category_rounded,
        income ? const Color(0xFF10B981) : const Color(0xFF64748B),
      );
    }
    final key = name.toLowerCase();
    for (final entry in _map.entries) {
      if (key.contains(entry.key)) return entry.value;
    }
    return CategoryIcon(
      income ? Icons.savings_rounded : Icons.category_rounded,
      income ? const Color(0xFF10B981) : const Color(0xFF64748B),
    );
  }
}
