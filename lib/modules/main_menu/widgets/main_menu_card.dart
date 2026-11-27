import 'package:flutter/material.dart';

import '../../../../data/models/design_pattern_category.dart';
import '../../../../themes.dart';
import 'category_header.dart';
import 'design_pattern_tile.dart';

class MainMenuCard extends StatefulWidget {
  const MainMenuCard({required this.category, required this.isDesktop, super.key});

  final DesignPatternCategory category;
  final bool isDesktop;

  @override
  State<MainMenuCard> createState() => _MainMenuCardState();
}

class _MainMenuCardState extends State<MainMenuCard> {
  bool _isExpanded = false;

  @override
  Widget build(BuildContext context) {
    final category = widget.category;
    final color = Color(category.color);
    final animationDuration = MediaQuery.maybeDisableAnimationsOf(context) ?? false
        ? Duration.zero
        : const Duration(milliseconds: 200);

    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        boxShadow: const [BoxShadow(color: appShadow, blurRadius: 18, offset: Offset(0, 8))],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: Card(
          shape: const RoundedRectangleBorder(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              CategoryHeader(
                category: category,
                isDesktop: widget.isDesktop,
                isExpanded: _isExpanded,
                onTap: () => setState(() => _isExpanded = !_isExpanded),
              ),
              if (widget.isDesktop)
                Expanded(
                  child: ListView.separated(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    itemBuilder: (context, index) =>
                        DesignPatternTile(designPattern: category.patterns[index], color: color),
                    separatorBuilder: (context, index) => const Divider(height: 1, indent: 20, endIndent: 20),
                    itemCount: category.patterns.length,
                  ),
                )
              else
                AnimatedSize(
                  duration: animationDuration,
                  curve: Curves.easeOut,
                  child: _isExpanded
                      ? Column(
                          children: [
                            const Divider(height: 1),
                            for (final designPattern in category.patterns)
                              DesignPatternTile(designPattern: designPattern, color: color),
                          ],
                        )
                      : const SizedBox.shrink(),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
