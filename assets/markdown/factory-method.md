## مخطط الكلاس

![مخطط كلاس طريقة المصنع](resource:assets/images/factory_method/factory_method.png)

## التنفيذ

### مخطط الكلاس

مخطط الكلاس اللي تحت بيوضّح تنفيذ نمط التصميم **طريقة المصنع**.

![مخطط تنفيذ كلاس طريقة المصنع](resource:assets/images/factory_method/factory_method_implementation.png)

`CustomDialog` كلاس مجرّد بيستخدم كأساس لكل نوافذ التنبيه المحددة:

- `getTitle()` - ميثود مجرّد بترجّع عنوان نافذة التنبيه. بتتستخدم في الـ UI؛
- `create()` - ميثود مجرّد بترجّع التنفيذ المحدد (مكوّن/ويدجت الـ UI) لنافذة التنبيه؛
- `show()` - بتستدعي الميثود `create()` عشان تبني (تنشئ) نافذة التنبيه وتعرضها في الـ UI.

`AndroidAlertDialog` و`IosAlertDialog` كلاسات ملموسة بترث من `CustomDialog` وبتنفّذ الدوالات المجردة بتاعته. `AndroidAlertDialog` بينشئ نافذة تنبيه بستايل Material من نوع `AlertDialog`، أما `IosAlertDialog` بينشئ نافذة تنبيه بستايل Cupertino من نوع `CupertinoAlertDialog`.

`Widget` و`CupertinoAlertDialog` و`AlertDialog` كلاسات (ويدجتات) جاهزة أصلاً في مكتبة Flutter.

`FactoryMethodExample` بيحتوي على كلاس `CustomDialog` عشان يعرض نافذة التنبيه المحددة من النوع ده باستخدام ميثود `show()`.

### CustomDialog

كلاس مجرّد لعرض نوافذ تنبيه مخصّصة. كلاس `CustomDialog` بينفّذ المنطق الأساسي لعرض النافذة (ميثود `show()`). أما إنشاء النافذة نفسه، فالميثود `create()` موجود كتوقيع بس، وكل كلاس ملموس بيرث من `CustomDialog` لازم ينفّذه ويرجّع كائن `Widget` مخصّص لنافذة التنبيه دي.

```dart
abstract class CustomDialog {
  const CustomDialog();

  String getTitle();
  Widget create(BuildContext context);

  Future<void> show(BuildContext context) => showDialog<void>(
        context: context,
        barrierDismissible: false,
        builder: create,
      );
}
```

### نوافذ التنبيه

- `AndroidAlertDialog` - كلاس تنبيه ملموس بيرث من `CustomDialog` وينفّذ ميثود `create()` باستخدام ويدجت `AlertDialog` بتاع Material.

```dart
class AndroidAlertDialog extends CustomDialog {
  const AndroidAlertDialog();

  @override
  String getTitle() => 'Android Alert Dialog';

  @override
  Widget create(BuildContext context) {
    return AlertDialog(
      title: Text(getTitle()),
      content: const Text('This is the material-style alert dialog!'),
      actions: <Widget>[
        TextButton(
          onPressed: Navigator.of(context).pop,
          child: const Text('Close'),
        ),
      ],
    );
  }
}
```

- `IosAlertDialog` - كلاس تنبيه ملموس بيرث من `CustomDialog` وينفّذ ميثود `create()` باستخدام ويدجت `CupertinoAlertDialog` بتاع Cupertino (iOS).

```dart
class IosAlertDialog extends CustomDialog {
  const IosAlertDialog();

  @override
  String getTitle() => 'iOS Alert Dialog';

  @override
  Widget create(BuildContext context) {
    return CupertinoAlertDialog(
      title: Text(getTitle()),
      content: const Text('This is the cupertino-style alert dialog!'),
      actions: <Widget>[
        CupertinoButton(
          onPressed: Navigator.of(context).pop,
          child: const Text('Close'),
        ),
      ],
    );
  }
}
```

### مثال

`FactoryMethodExample` بيحتوي على قائمة بكائنات `CustomDialog`. بعد ما نختار النافذة المحددة من القائمة ونستدعي ميثود `showCustomDialog()`، النافذة المختارة بتتعرض باستدعاء ميثود `show()` عليها.
زي ما تشوف في ميثود `showCustomDialog()`، هي مش مهمّها التنفيذ المحدد لنافذة التنبيه طالما إنها بترث من كلاس `CustomDialog` وبتدّي ميثود `show()`. كمان تنفيذ ويدجت النافذة متغلف ومعرّف في ميثود مصنع منفصلة (جوه التنفيذ المحدد لكلاس `CustomDialog` - ميثود `create()`). فمنطق الـ UI مش مرتبط بقوة بأي كلاس تنبيه معيّن، وتفاصيل تنفيذه ممكن تتغيّر بشكل مستقل من غير ما تأثّر على تنفيذ الـ UI نفسه.

```dart
class FactoryMethodExample extends StatefulWidget {
  const FactoryMethodExample();

  @override
  _FactoryMethodExampleState createState() => _FactoryMethodExampleState();
}

class _FactoryMethodExampleState extends State<FactoryMethodExample> {
  final List<CustomDialog> customDialogList = const [
    AndroidAlertDialog(),
    IosAlertDialog(),
  ];

  var _selectedDialogIndex = 0;

  Future _showCustomDialog(BuildContext context) async {
    final selectedDialog = customDialogList[_selectedDialogIndex];

    await selectedDialog.show(context);
  }

  void _setSelectedDialogIndex(int? index) {
    if (index == null) return;

    setState(() => _selectedDialogIndex = index);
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
            DialogSelection(
              customDialogList: customDialogList,
              selectedIndex: _selectedDialogIndex,
              onChanged: _setSelectedDialogIndex,
            ),
            const SizedBox(height: LayoutConstants.spaceL),
            PlatformButton(
              materialColor: Colors.black,
              materialTextColor: Colors.white,
              onPressed: () => _showCustomDialog(context),
              text: 'Show Dialog',
            ),
          ],
        ),
      ),
    );
  }
}
```
