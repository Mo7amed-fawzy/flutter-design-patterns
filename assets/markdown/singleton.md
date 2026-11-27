## مخطط الكلاس

![مخطط كلاس المفرد](resource:assets/images/singleton/singleton.png)

## التنفيذ

### مخطط الكلاس

المخطط بيوضّح تنفيذ نمط المفرد بالتعريف بس (كلاس `ExampleStateByDefinition`). اختاروا مخطط الكلاس ده لأنه بيمثّل مخطط كلاس المفرد العام بشكل أدقّ.

![مخطط تنفيذ نمط المفرد](resource:assets/images/singleton/singleton_implementation.png)

### ExampleStateBase

كلاس أساسي لتجريد حالة المثال، وفيه قيمة نص ابتدائية وخاصية نص واحدة وميثودز للتعامل معاها.

```dart
base class ExampleStateBase {
  @protected
  late String initialText;
  @protected
  late String stateText;
  String get currentText => stateText;

  void setStateText(String text) {
    stateText = text;
  }

  void reset() {
    stateText = initialText;
  }
}
```

### تنفيذات حالة المثال

حالة المثال متنفّذة بـ3 طرق مختلفة:

- ExampleStateByDefinition - حالة المثال مفرد متنفّذ بالتعريف.

```dart
final class ExampleStateByDefinition extends ExampleStateBase {
  static ExampleStateByDefinition? _instance;

  ExampleStateByDefinition._internal() {
    initialText = "A new 'ExampleStateByDefinition' instance has been created.";
    stateText = initialText;
  }

  static ExampleStateByDefinition getState() {
    return _instance ??= ExampleStateByDefinition._internal();
  }
}
```

- ExampleState - حالة المثال مفرد متنفّذ باستخدام إمكانيات لغة Dart.

```dart
final class ExampleState extends ExampleStateBase {
  static final ExampleState _instance = ExampleState._internal();

  factory ExampleState() {
    return _instance;
  }

  ExampleState._internal() {
    initialText = "A new 'ExampleState' instance has been created.";
    stateText = initialText;
  }
}
```

- ExampleStateWithoutSingleton - حالة المثال متنفّذة من غير استخدام نمط المفرد.

```dart
final class ExampleStateWithoutSingleton extends ExampleStateBase {
  ExampleStateWithoutSingleton() {
    initialText =
        "A new 'ExampleStateWithoutSingleton' instance has been created.";
    stateText = initialText;
  }
}
```

### مثال

المثال بيستخدم كل التنفيذات الثلاثة للحالة. تنفيذات المفرد (`ExampleStateByDefinition` و`ExampleState`) بيعملوا كائن حالة جديد بس أول مرّة يتعمل فيها ويدجت `SingletonExample`، أما نسخة `ExampleStateWithoutSingleton` فبتتعمل كل مرّة يتعمل فيها ويدجت `SingletonExample`.

```dart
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

  void _setTextValues([String text = 'Singleton']) {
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
        padding: const EdgeInsets.symmetric(
          horizontal: LayoutConstants.paddingL,
        ),
        child: Column(
          children: <Widget>[
            for (final state in stateList)
              Padding(
                padding: const EdgeInsets.only(
                  bottom: LayoutConstants.paddingL,
                ),
                child: SingletonExampleCard(text: state.currentText),
              ),
            const SizedBox(height: LayoutConstants.spaceL),
            PlatformButton(
              materialColor: Colors.black,
              materialTextColor: Colors.white,
              onPressed: _setTextValues,
              text: "Change states' text to 'Singleton'",
            ),
            PlatformButton(
              materialColor: Colors.black,
              materialTextColor: Colors.white,
              onPressed: _reset,
              text: 'Reset',
            ),
            const SizedBox(height: LayoutConstants.spaceXL),
            const Text(
              "Note: change states' text and navigate the application (e.g. go to main menu, then go back to this example) to see how the Singleton state behaves!",
              textAlign: TextAlign.justify,
            ),
          ],
        ),
      ),
    );
  }
}
```
