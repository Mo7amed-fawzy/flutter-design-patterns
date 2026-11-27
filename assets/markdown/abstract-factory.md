## مخطط الكلاس

![مخطط كلاس نمط مصنع الأشكال المجرد](resource:assets/images/abstract_factory/abstract_factory.png)

## التنفيذ

### مخطط الكلاس

مخطط الكلاس اللي تحت بيوضّح إزاي اتطبّق نمط **مصنع الأشكال المجرد**.

![مخطط كلاس تنفيذ مصنع الأشكال المجرد](resource:assets/images/abstract_factory/abstract_factory_implementation.png)

`IWidgetsFactory` بيعرّف واجهة مشتركة لكل مصانع الويدجتات المحددة:

- `getTitle()` - بيرجّع عنوان المصنع. بيُستخدم في الواجهة;
- `createActivityIndicator()` - بيرجّع التنفيذ المحدد (مكوّن/ويدجت واجهة) لمؤشر النشاط (العملية) اللي بينفّذ الواجهة `IActivityIndicator`;
- `createSlider()` - بيرجّع التنفيذ المحدد (مكوّن/ويدجت واجهة) للسلايدر اللي بينفّذ الواجهة `ISlider`;
- `createSwitch()` - بيرجّع التنفيذ المحدد (مكوّن/ويدجت واجهة) لزر المفتاح اللي بينفّذ الواجهة `ISwitch`.

`MaterialWidgetsFactory` و`CupertinoWidgetsFactory` هما تنفيذان ملموسان للواجهة `IWidgetsFactory`. `MaterialWidgetsFactory` بيخلق مكوّنات (ويدجتات) بستايل Material، و`CupertinoWidgetsFactory` بيخلق ويدجتات بستايل Cupertino.

`IActivityIndicator` و`ISlider` و`ISwitch` واجهات بتعرّف دالة `render()` لكل مكوّن. والويدجتات بتاعة Material وCupertino كلها بتنفّذها.

`AndroidActivityIndicator` و`AndroidSlider` و`AndroidSwitch` هم تنفيذات ملموسة لويدجتات Material، وبيطبّقوا دالة `render()` بتاعة الواجهات المناظرة.

`IosActivityIndicator` و`IosSlider` و`IosSwitch` هم تنفيذات ملموسة لويدجتات Cupertino، وبيطبّقوا دالة `render()` بتاعة الواجهات المناظرة.

`AbstractFactoryExample` فيه ليستة مصانع بتنفّذ الواجهة `IWidgetsFactory`. بعد ما تختار مصنع معيّن، المثال بيستخدم دواله لخلق الويدجتات/مكوّنات الواجهة المناظرة.

### IWidgetsFactory

واجهة بتعرّف دوال لازم مصانع معيّنة تنفّذها. الدوال دي بتُستخدم لخلق مكوّنات (ويدجتات) من النوع اللي المصنع الملموس بيحدّده.

```dart
abstract interface class IWidgetsFactory {
  String getTitle();
  IActivityIndicator createActivityIndicator();
  ISlider createSlider();
  ISwitch createSwitch();
}
```

### مصانع الويدجتات

- `MaterialWidgetsFactory` - مصنع ملموس بينفّذ الواجهة `IWidgetsFactory` ودوالها، وبيخلق ويدجتات بستايل Material.

```dart
class MaterialWidgetsFactory implements IWidgetsFactory {
  const MaterialWidgetsFactory();

  @override
  String getTitle() => 'Android widgets';

  @override
  IActivityIndicator createActivityIndicator() =>
      const AndroidActivityIndicator();

  @override
  ISlider createSlider() => const AndroidSlider();

  @override
  ISwitch createSwitch() => const AndroidSwitch();
}
```

- `CupertinoWidgetsFactory` - مصنع ملموس بينفّذ الواجهة `IWidgetsFactory` ودوالها، وبيخلق ويدجتات بستايل Cupertino.

```dart
class CupertinoWidgetsFactory implements IWidgetsFactory {
  const CupertinoWidgetsFactory();

  @override
  String getTitle() => 'iOS widgets';

  @override
  IActivityIndicator createActivityIndicator() => const IosActivityIndicator();

  @override
  ISlider createSlider() => const IosSlider();

  @override
  ISwitch createSwitch() => const IosSwitch();
}
```

### IActivityIndicator

واجهة بتعرّف دالة `render()` لرسم مكوّن مؤشر النشاط (الويدجت).

```dart
abstract interface class IActivityIndicator {
  Widget render();
}
```

### ويدجتات مؤشر النشاط

- `AndroidActivityIndicator` - تنفيذ محدد لمكوّن مؤشر النشاط، بيرجّع الويدجت بتاع Material `CircularProgressIndicator`.

```dart
class AndroidActivityIndicator implements IActivityIndicator {
  const AndroidActivityIndicator();

  @override
  Widget render() {
    return CircularProgressIndicator(
      backgroundColor: const Color(0xFFECECEC),
      valueColor: AlwaysStoppedAnimation<Color>(
        Colors.black.withOpacity(0.65),
      ),
    );
  }
}
```

- `IosActivityIndicator` - تنفيذ محدد لمكوّن مؤشر النشاط، بيرجّع الويدجت بتاع Cupertino `CupertinoActivityIndicator`.

```dart
class IosActivityIndicator implements IActivityIndicator {
  const IosActivityIndicator();

  @override
  Widget render() {
    return const CupertinoActivityIndicator();
  }
}
```

### ISlider

واجهة بتعرّف دالة `render()` لرسم مكوّن السلايدر (الويدجت).

```dart
abstract interface class ISlider {
  Widget render(double value, ValueSetter<double> onChanged);
}
```

### ويدجتات السلايدر

- `AndroidSlider` - تنفيذ محدد لمكوّن السلايدر، بيرجّع الويدجت بتاع Material `Slider`.

```dart
class AndroidSlider implements ISlider {
  const AndroidSlider();

  @override
  Widget render(double value, ValueSetter<double> onChanged) {
    return Slider(
      activeColor: Colors.black,
      inactiveColor: Colors.grey,
      max: 100.0,
      value: value,
      onChanged: onChanged,
    );
  }
}
```

- `IosSlider` - تنفيذ محدد لمكوّن السلايدر، بيرجّع الويدجت بتاع Cupertino `CupertinoSlider`.

```dart
class IosSlider implements ISlider {
  const IosSlider();

  @override
  Widget render(double value, ValueSetter<double> onChanged) {
    return CupertinoSlider(
      max: 100.0,
      value: value,
      onChanged: onChanged,
    );
  }
}
```

### ISwitch

واجهة بتعرّف دالة `render()` لرسم مكوّن المفتاح (الويدجت).

```dart
abstract interface class ISwitch {
  Widget render({required bool value, required ValueSetter<bool> onChanged});
}
```

### ويدجتات المفتاح

- `AndroidSwitch` - تنفيذ محدد لمكوّن زر المفتاح، بيرجّع الويدجت بتاع Material `Switch`.

```dart
class AndroidSwitch implements ISwitch {
  const AndroidSwitch();

  @override
  Widget render({required bool value, required ValueSetter<bool> onChanged}) {
    return Switch(
      activeColor: Colors.black,
      value: value,
      onChanged: onChanged,
    );
  }
}
```

- `IosSwitch` - تنفيذ محدد لمكوّن زر المفتاح، بيرجّع الويدجت بتاع Cupertino `CupertinoSwitch`.

```dart
class IosSwitch implements ISwitch {
  const IosSwitch();

  @override
  Widget render({required bool value, required ValueSetter<bool> onChanged}) {
    return CupertinoSwitch(
      value: value,
      onChanged: onChanged,
    );
  }
}
```

### المثال

`AbstractFactoryExample` فيه ليستة كائنات `IWidgetsFactory` (مصانع). بعد اختيار مصنع من الليستة، الويدجتات المناظرة تتخلق بدوال المصنع وتتقدَّم للواجهة.

زي ما تشوف في دالة `build()`، مثال الويدجت مش مهتم بالمصنع الملموس المختار طول ما بينفّذ الواجهة `IWidgetsFactory`، ودوالها بترجّع مكوّنات بتنفّذ الواجهات المشتركة بين كل المصانع وتوفّر دوال `render()` اللي الواجهة بتستخدمها. كمان تنفيذ الويدجتات المحددة مخفي وجوه كلاسات ويدجت منفصلة بتنفّذ `render()`. يعني منطق الواجهة مش مرتبط بقوة بأي مصنع أو كلاس مكوّن، وتقدر تغيّر تفاصيل التنفيذ من غير ما تلمس تنفيذ الواجهة نفسها.

```dart
class AbstractFactoryExample extends StatefulWidget {
  const AbstractFactoryExample();

  @override
  _AbstractFactoryExampleState createState() => _AbstractFactoryExampleState();
}

class _AbstractFactoryExampleState extends State<AbstractFactoryExample> {
  final List<IWidgetsFactory> widgetsFactoryList = const [
    MaterialWidgetsFactory(),
    CupertinoWidgetsFactory(),
  ];

  var _selectedFactoryIndex = 0;

  late IActivityIndicator _activityIndicator;

  late ISlider _slider;
  var _sliderValue = 50.0;
  String get _sliderValueString => _sliderValue.toStringAsFixed(0);

  late ISwitch _switch;
  var _switchValue = false;
  String get _switchValueString => _switchValue ? 'ON' : 'OFF';

  @override
  void initState() {
    super.initState();
    _createWidgets();
  }

  void _createWidgets() {
    _activityIndicator =
        widgetsFactoryList[_selectedFactoryIndex].createActivityIndicator();
    _slider = widgetsFactoryList[_selectedFactoryIndex].createSlider();
    _switch = widgetsFactoryList[_selectedFactoryIndex].createSwitch();
  }

  void _setSelectedFactoryIndex(int? index) {
    if (index == null) return;

    setState(() {
      _selectedFactoryIndex = index;
      _createWidgets();
    });
  }

  void _setSliderValue(double value) => setState(() => _sliderValue = value);

  void _setSwitchValue(bool value) => setState(() => _switchValue = value);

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
            FactorySelection(
              widgetsFactoryList: widgetsFactoryList,
              selectedIndex: _selectedFactoryIndex,
              onChanged: _setSelectedFactoryIndex,
            ),
            const SizedBox(height: LayoutConstants.spaceL),
            Text(
              'Widgets showcase',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: LayoutConstants.spaceXL),
            Text(
              'Process indicator',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: LayoutConstants.spaceL),
            _activityIndicator.render(),
            const SizedBox(height: LayoutConstants.spaceXL),
            Text(
              'Slider ($_sliderValueString%)',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: LayoutConstants.spaceL),
            _slider.render(_sliderValue, _setSliderValue),
            const SizedBox(height: LayoutConstants.spaceXL),
            Text(
              'Switch ($_switchValueString)',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: LayoutConstants.spaceL),
            _switch.render(
              value: _switchValue,
              onChanged: _setSwitchValue,
            ),
          ],
        ),
      ),
    );
  }
}
```
