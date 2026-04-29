import 'package:flutter/material.dart';

class AppCategories {
  static const List<Map<String, dynamic>> list = [
    {"name": "Food", "icon": Icons.fastfood},
    {"name": "Transport", "icon": Icons.directions_car},
    {"name": "Bills", "icon": Icons.receipt_long},
    {"name": "Shopping", "icon": Icons.shopping_bag},
    {"name": "Health", "icon": Icons.local_hospital},
    {"name": "Entertainment", "icon": Icons.movie},
    {"name": "Education", "icon": Icons.school},
    {"name": "Subscriptions", "icon": Icons.subscriptions},
    {"name": "Recharge", "icon": Icons.bolt},
    {"name": "Travel", "icon": Icons.flight},
    {"name": "Fuel", "icon": Icons.local_gas_station},
    {"name": "Rent", "icon": Icons.home},
    {"name": "Gifts", "icon": Icons.card_giftcard},
    {"name": "Pets", "icon": Icons.pets},
    {"name": "Other", "icon": Icons.category},
  ];

  static IconData getIcon(String name) {
    final normalized = name.trim().toLowerCase();

    return list.firstWhere(
          (e) => (e["name"] as String).toLowerCase() == normalized,
      orElse: () => {"icon": Icons.category},
    )["icon"];
  }
}