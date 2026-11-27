import 'package:flutter/material.dart';

import '../../../../data/models/design_pattern_category.dart';
import 'category_badge.dart';

class CategoryHeader extends StatelessWidget {
  const CategoryHeader({
    required this.category,
    required this.isDesktop,
    required this.isExpanded,
    required this.onTap,
    super.key,
  });

  final DesignPatternCategory category;
  final bool isDesktop;
  final bool isExpanded;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = Color(category.color);

    return Material(
      color: color,
      child: InkWell(
        onTap: isDesktop ? null : onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
          child: Row(
            children: [
              CategoryBadge(categoryId: category.id),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      category.title,
                      style: const TextStyle(
                        fontFamily: 'Tajawal',
                        fontSize: 24,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _patternCountText(category.patterns.length),
                      style: TextStyle(
                        fontFamily: 'Tajawal',
                        fontSize: 14,
                        color: Colors.white.withValues(alpha: 0.92),
                      ),
                    ),
                  ],
                ),
              ),
              if (!isDesktop) Icon(isExpanded ? Icons.expand_less : Icons.expand_more, color: Colors.white, size: 28),
            ],
          ),
        ),
      ),
    );
  }

  String _patternCountText(int count) => switch (count) {
    1 => 'نمط واحد',
    2 => 'نمطان',
    _ => '$count أنماط',
  };
}
