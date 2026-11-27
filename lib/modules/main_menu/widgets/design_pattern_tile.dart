import 'package:flutter/material.dart';

import '../../../../data/models/design_pattern.dart';
import '../../../../navigation/router.dart';
import '../../../../themes.dart';

class DesignPatternTile extends StatelessWidget {
  const DesignPatternTile({required this.designPattern, required this.color, super.key});

  final DesignPattern designPattern;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: appSurface,
      child: InkWell(
        onTap: () => DesignPatternDetailsRoute(designPattern.id).go(context),
        child: Padding(
          padding: const EdgeInsetsDirectional.only(start: 20, end: 20, top: 16, bottom: 16),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsetsDirectional.only(top: 8),
                child: Container(
                  width: 10,
                  height: 10,
                  decoration: BoxDecoration(color: color, shape: BoxShape.circle),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      designPattern.title,
                      style: const TextStyle(
                        fontFamily: 'Tajawal',
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: appForeground,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      designPattern.description,
                      style: const TextStyle(
                        fontFamily: 'Tajawal',
                        fontSize: 14,
                        color: appMutedForeground,
                        height: 1.45,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Padding(
                padding: const EdgeInsetsDirectional.only(top: 12),
                child: Icon(Icons.chevron_left, color: color, size: 22),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
