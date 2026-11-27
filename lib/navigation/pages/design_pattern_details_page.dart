import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../constants/constants.dart';
import '../../data/repositories/design_pattern_categories_repository.dart';
import '../../modules/design_pattern_details/layouts/layouts.dart';
import '../../themes.dart';

class DesignPatternDetailsPage extends ConsumerWidget {
  const DesignPatternDetailsPage({required this.id});

  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final designPattern = ref.watch(designPatternProvider(id));

    return designPattern.when(
      data: (pattern) => LayoutBuilder(
        builder: (context, constraints) {
          if (constraints.maxWidth > LayoutConstants.screenDesktop) {
            return SinglePageLayout(designPattern: pattern);
          }

          return TabsLayout(designPattern: pattern);
        },
      ),
      loading: () => const Center(
        child: CircularProgressIndicator(
          backgroundColor: appSoftSurface,
          valueColor: AlwaysStoppedAnimation<Color>(appPrimary),
        ),
      ),
      error: (_, _) => Center(child: Text('آه، حصل حاجة غلط...', style: Theme.of(context).textTheme.titleMedium)),
    );
  }
}
