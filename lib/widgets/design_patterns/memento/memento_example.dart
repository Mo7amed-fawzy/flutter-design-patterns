import 'package:flutter/material.dart';

import '../../../constants/constants.dart';
import '../../../design_patterns/memento/memento.dart';
import '../../../themes.dart';
import '../../platform_specific/platform_button.dart';
import 'shape_container.dart';

class MementoExample extends StatefulWidget {
  const MementoExample();

  @override
  _MementoExampleState createState() => _MementoExampleState();
}

class _MementoExampleState extends State<MementoExample> {
  final _commandHistory = CommandHistory();
  final _originator = Originator();

  void _randomiseProperties() {
    final command = RandomisePropertiesCommand(_originator);
    _executeCommand(command);
  }

  void _executeCommand(ICommand command) => setState(() {
    command.execute();
    _commandHistory.add(command);
  });

  void _undo() => setState(() => _commandHistory.undo());

  @override
  Widget build(BuildContext context) {
    return ScrollConfiguration(
      behavior: const ScrollBehavior(),
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: LayoutConstants.paddingL),
        child: Column(
          children: <Widget>[
            ShapeContainer(shape: _originator.state),
            const SizedBox(height: LayoutConstants.spaceM),
            PlatformButton(
              materialColor: appPrimary,
              materialTextColor: Colors.white,
              onPressed: _randomiseProperties,
              text: 'خلي الخصائص عشوائية',
            ),
            const Divider(),
            PlatformButton(
              materialColor: appPrimary,
              materialTextColor: Colors.white,
              onPressed: _commandHistory.isEmpty ? null : _undo,
              text: 'تراجع',
            ),
            const SizedBox(height: LayoutConstants.spaceM),
          ],
        ),
      ),
    );
  }
}
