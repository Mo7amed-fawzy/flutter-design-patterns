import 'package:flutter/material.dart';

import '../../../../constants/constants.dart';
import '../../../../design_patterns/prototype/prototype.dart';
import '../../../../themes.dart';
import '../../../platform_specific/platform_button.dart';

class ShapeColumn extends StatelessWidget {
  final Shape shape;
  final Shape? shapeClone;
  final VoidCallback onRandomisePropertiesPressed;
  final VoidCallback onClonePressed;

  const ShapeColumn({
    required this.shape,
    required this.shapeClone,
    required this.onRandomisePropertiesPressed,
    required this.onClonePressed,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: <Widget>[
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: <Widget>[
            Expanded(
              child: _ShapeWithLabel(label: 'الشكل الأصلي', child: shape.render()),
            ),
            Expanded(
              child: _ShapeWithLabel(
                label: 'الشكل المستنسخ',
                child: shapeClone == null
                    ? const SizedBox(height: 120.0, width: 120.0, child: Placeholder())
                    : shapeClone!.render(),
              ),
            ),
          ],
        ),
        PlatformButton(
          materialColor: appPrimary,
          materialTextColor: Colors.white,
          onPressed: onRandomisePropertiesPressed,
          text: 'خلي الخصائص عشوائية',
        ),
        PlatformButton(
          materialColor: appPrimary,
          materialTextColor: Colors.white,
          onPressed: onClonePressed,
          text: 'انسخ',
        ),
      ],
    );
  }
}

class _ShapeWithLabel extends StatelessWidget {
  final String label;
  final Widget child;

  const _ShapeWithLabel({required this.label, required this.child});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: <Widget>[
        Text(label),
        const SizedBox(height: LayoutConstants.spaceM),
        child,
      ],
    );
  }
}
