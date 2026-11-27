import 'package:flutter/material.dart';

import '../../../themes.dart';

class ModeSwitcher extends StatelessWidget {
  final String title;
  final bool activated;
  final ValueSetter<bool>? onChanged;

  const ModeSwitcher({required this.title, required this.activated, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return SwitchListTile.adaptive(
      title: Text(title),
      activeTrackColor: appPrimary,
      value: activated,
      onChanged: onChanged,
    );
  }
}
