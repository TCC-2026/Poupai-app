import 'package:flutter/material.dart';

class AppCategories {
  static const Map<String, IconData> incomeCategories = {
    'Salário': Icons.work_outline,
    'Extras': Icons.add_business_outlined,
    'Benefícios': Icons.card_giftcard,
    'Rendimentos': Icons.trending_up,
    'Vendas': Icons.sell_outlined,
    'Estorno': Icons.assignment_return_outlined,
    'Outros': Icons.add_circle_outline,
  };

  static const Map<String, IconData> expenseCategories = {
    'Alimentação': Icons.restaurant,
    'Transporte': Icons.directions_car_outlined,
    'Moradia': Icons.home_outlined,
    'Saúde': Icons.medical_services_outlined,
    'Lazer': Icons.movie_outlined,
    'Educação': Icons.school_outlined,
    'Assinaturas': Icons.subscriptions_outlined,
    'Vestuário': Icons.checkroom_outlined,
    'Viagem': Icons.flight_takeoff_outlined,
    'Aportes': Icons.savings_outlined,
    'Outros': Icons.more_horiz_outlined,
  };

  static Map<String, IconData> get allCategories => {
    ...incomeCategories,
    ...expenseCategories,
  };
}
