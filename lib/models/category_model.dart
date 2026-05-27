import 'package:flutter/material.dart';

class CategoryModel {
  const CategoryModel({
    required this.id,
    required this.name,
    required this.iconName,
  });

  final String id;
  final String name;
  final String iconName;

  IconData get icon {
    return switch (iconName) {
      'sports_esports' => Icons.sports_esports,
      'auto_awesome' => Icons.auto_awesome,
      'sports_soccer' => Icons.sports_soccer,
      'extension' => Icons.extension,
      'directions_car' => Icons.directions_car,
      'psychology' => Icons.psychology,
      _ => Icons.category,
    };
  }

  factory CategoryModel.fromJson(Map<String, dynamic> json) {
    return CategoryModel(
      id: json['id'] as String,
      name: json['name'] as String,
      iconName: json['icon'] as String,
    );
  }
}
