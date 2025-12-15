import 'package:flutter/material.dart';

class CategoryStyle {
  final String id; // The key used in the API
  final String label; // Unused for now if same as ID, but good for localization
  final IconData icon;
  final Color color;

  const CategoryStyle({
    required this.id,
    required this.label,
    required this.icon,
    required this.color,
  });
}

class CategoryUtils {
  static const CategoryStyle others = CategoryStyle(
    id: 'Otros',
    label: 'Otros',
    icon: Icons.category,
    color: Color(0xFF95A5A6), // Grey
  );

  static const List<CategoryStyle> categories = [
    CategoryStyle(
      id: 'vegetales',
      label: 'Vegetales',
      icon: Icons.eco,
      color: Color(0xFF27AE60), // Green
    ),
    CategoryStyle(
      id: 'frutas',
      label: 'Frutas',
      icon: Icons.local_florist,
      color: Color(0xFFE67E22), // Orange
    ),
    CategoryStyle(
      id: 'carnes',
      label: 'Carnes',
      icon: Icons.set_meal,
      color: Color(0xFFC0392B), // Red
    ),
    CategoryStyle(
      id: 'lacteos',
      label: 'Lácteos',
      icon: Icons.water_drop, // somewhat close to milk
      color: Color(0xFF3498DB), // Blue
    ),
    CategoryStyle(
      id: 'granos', // Rice, beans...
      label: 'Granos',
      icon: Icons.grass,
      color: Color(0xFFD35400), // Pumpkin
    ),
    CategoryStyle(
      id: 'carbohidratos', // Generic
      label: 'Carbohidratos',
      icon: Icons.bakery_dining,
      color: Color(0xFFF1C40F), // Yellow
    ),
    CategoryStyle(
      id: 'bebidas',
      label: 'Bebidas',
      icon: Icons.local_drink,
      color: Color(0xFF9B59B6), // Purple
    ),
     CategoryStyle(
      id: 'snacks',
      label: 'Snacks',
      icon: Icons.cookie,
      color: Color(0xFF8E44AD), // Dark Purple
    ),
  ];

  static CategoryStyle getStyle(String categoryName) {
    // Normalize string: lowercase and trim
    final normalized = categoryName.trim().toLowerCase();
    
    try {
      return categories.firstWhere(
        (cat) => cat.id == normalized,
        orElse: () => others,
      );
    } catch (e) {
      return others;
    }
  }
}
