import 'package:flutter/material.dart';

class CategoryBadge extends StatelessWidget {
  const CategoryBadge({required this.categoryId, super.key});

  final String categoryId;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 52,
      height: 52,
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.18),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.white.withValues(alpha: 0.55), width: 2),
      ),
      child: Icon(_iconForCategory(categoryId), color: Colors.white, size: 26),
    );
  }

  IconData _iconForCategory(String id) => switch (id) {
    'creational' => Icons.auto_awesome,
    'structural' => Icons.account_tree,
    'behavioral' => Icons.bolt,
    _ => Icons.design_services,
  };
}
