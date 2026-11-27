import 'package:flutter/material.dart';

import '../../../constants/constants.dart';
import '../../../design_patterns/singleton/singleton.dart';
import '../../../themes.dart';
import '../../platform_specific/platform_button.dart';
import 'singleton_example_card.dart';

class SingletonExample extends StatefulWidget {
  const SingletonExample();

  @override
  _SingletonExampleState createState() => _SingletonExampleState();
}

class _SingletonExampleState extends State<SingletonExample> {
  final List<ExampleStateBase> stateList = [
    ExampleState(),
    ExampleStateByDefinition.getState(),
    ExampleStateWithoutSingleton(),
  ];

  void _setTextValues([String text = 'مفرد']) {
    for (final state in stateList) {
      state.setStateText(text);
    }
    setState(() {});
  }

  void _reset() {
    for (final state in stateList) {
      state.reset();
    }
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return ScrollConfiguration(
      behavior: const ScrollBehavior(),
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: LayoutConstants.paddingL),
        child: Column(
          children: <Widget>[
            for (final state in stateList)
              Padding(
                padding: const EdgeInsets.only(bottom: LayoutConstants.paddingL),
                child: SingletonExampleCard(text: state.currentText),
              ),
            const SizedBox(height: LayoutConstants.spaceL),
            PlatformButton(
              materialColor: appPrimary,
              materialTextColor: Colors.white,
              onPressed: _setTextValues,
              text: "غيّر نص الحالات لـ 'مفرد'",
            ),
            PlatformButton(
              materialColor: appPrimary,
              materialTextColor: Colors.white,
              onPressed: _reset,
              text: 'إعادة ضبط',
            ),
            const SizedBox(height: LayoutConstants.spaceXL),
            const Text(
              "ملاحظة: غيّر نص الحالات واتصفح التطبيق (زي مثلاً روح للقائمة الرئيسية وبعدين ارجع للمثال ده) عشان تشوف حالة المفرد بتتصرف إزاي!",
              textAlign: TextAlign.justify,
            ),
          ],
        ),
      ),
    );
  }
}
