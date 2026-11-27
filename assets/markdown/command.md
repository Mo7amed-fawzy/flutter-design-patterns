## مخطط الكلاس

![مخطط كلاس نمط الأمر](resource:assets/images/command/command.png)

## التنفيذ

### مخطط الكلاس

مخطط الكلاس اللي تحت بيوضّح إزاي اتطبّق نمط **الأمر**.

![مخطط كلاس تنفيذ الأمر](resource:assets/images/command/command_implementation.png)

`Command` بيعرّف واجهة مشتركة لكل الأوامر المحددة:

- `execute()` - بينفّذ الأمر;
- `getTitle()` - بيرجّع عنوان الأمر. بيُستخدم في واجهة سجل الأوامر;
- `undo()` - بيلغي الأمر وبيرجّع المستقبِل للحالة السابقة.

`ChangeColorCommand` و`ChangeHeightCommand` و`ChangeWidthCommand` هم تنفيذات ملموسة للواجهة `Command`.

`Shape` كلاس مستقبِل بيخزّن خصائص كتير بتعرّف الشكل المعروض في الواجهة: `color` و`height` و`width`.

`CommandHistory` كلاس بسيط بيخزّن ليستة الأوامر اللي اتنفّذت بالفعل (`commandList`) وبيوفّر دوال لإضافة أمر جديد لسجل الأوامر (`add()`) وإلغاء آخر أمر من الليستة (`undo()`).

`CommandExample` بيهيّئ ويحتوي على كائنَي `CommandHistory` و`Shape`. والكلاس كمان فيه ويدجتات `PlatformButton` كتير، كل واحد فيهم ليه تنفيذ محدد من `Command`. لما الزر يتضغط، الأمر يتنفّذ ويتضاف لليستة سجل الأوامر في كائن `CommandHistory`.

### Shape

كلاس بسيط لتخزين معلومات الشكل: لونه وارتفاعه وعرضه. والكلاس كمان فيه constructor عشان ينشئ كائن شكل بقيم ابتدائية محددة مسبقًا.

```dart
class Shape {
  Shape.initial()
      : color = Colors.black,
        height = 150.0,
        width = 150.0;

  Color color;
  double height;
  double width;
}
```

### Command

واجهة بعرّف دوال لازم كلاسات الأوامر المحددة تنفّذها.

```dart
abstract interface class Command {
  void execute();
  String getTitle();
  void undo();
}
```

### الأوامر

- `ChangeColorCommand` - تنفيذ محدد للأمر بيغيّر لون كائن `Shape`.

```dart
class ChangeColorCommand implements Command {
  ChangeColorCommand(this.shape) : previousColor = shape.color;

  final Color previousColor;
  Shape shape;

  @override
  String getTitle() => 'Change color';

  @override
  void execute() => shape.color = Color.fromRGBO(
        random.integer(255),
        random.integer(255),
        random.integer(255),
        1.0,
      );

  @override
  void undo() => shape.color = previousColor;
}
```

- `ChangeHeightCommand` - تنفيذ محدد للأمر بيغيّر ارتفاع كائن `Shape`.

```dart
class ChangeHeightCommand implements Command {
  ChangeHeightCommand(this.shape) : previousHeight = shape.height;

  final double previousHeight;
  Shape shape;

  @override
  String getTitle() => 'Change height';

  @override
  void execute() => shape.height = random.integer(150, min: 50).toDouble();

  @override
  void undo() => shape.height = previousHeight;
}
```

- `ChangeWidthCommand` - تنفيذ محدد للأمر بيغيّر عرض كائن `Shape`.

```dart
class ChangeWidthCommand implements Command {
  ChangeWidthCommand(this.shape) : previousWidth = shape.width;

  final double previousWidth;
  Shape shape;

  @override
  String getTitle() => 'Change width';

  @override
  void execute() => shape.width = random.integer(150, min: 50).toDouble();

  @override
  void undo() => shape.width = previousWidth;
}
```

### CommandHistory

كلاس بسيط بيخزّن ليستة الأوامر اللي اتنفّذت. والكلاس كمان بيوفّر getters `isEmpty` و`commandHistoryList` عشان يرجّعوا true لو ليستة سجل الأوامر فاضية، ويرجّعوا ليستة أسماء الأوامر المخزّنة في السجل بالترتيب. تقدر تضيف أمر جديد بدالة `add()` وتلغي آخر أمر بدالة `undo()` (لو الليستة مش فاضية).

```dart
class CommandHistory {
  final _commandList = ListQueue<Command>();

  bool get isEmpty => _commandList.isEmpty;
  List<String> get commandHistoryList =>
      _commandList.map((c) => c.getTitle()).toList();

  void add(Command command) => _commandList.add(command);

  void undo() {
    if (_commandList.isEmpty) return;

    _commandList.removeLast().undo();
  }
}
```

### المثال

`CommandExample` فيه كائنَي `CommandHistory` و`Shape`. والويدجت كمان فيه مكوّنات `PlatformButton` كتير، كل واحد بيستخدم دالة محددة تنفّذ أمر معيّن. بعد تنفيذ الأمر، بيتضاف لليستة سجل الأوامر في كائن `CommandHistory`. لو السجل مش فاضي، زر `Undo` بيكون مفعّل وتقدر تلغي آخر أمر.

زي ما تشوف في المثال، كود العميل (عناصر الواجهة، سجل الأوامر، إلخ) مش مرتبط بكلاسات الأوامر الملموسة لأنه بيتعامل مع الأوامر عبر واجهة الأوامر. الطريقة دي بتخلّي إضافة أوامر جديدة للتطبيق سهلة من غير ما تكسر أي كود موجود.

```dart
class CommandExample extends StatefulWidget {
  const CommandExample();

  @override
  _CommandExampleState createState() => _CommandExampleState();
}

class _CommandExampleState extends State<CommandExample> {
  final _commandHistory = CommandHistory();
  final _shape = Shape.initial();

  void _changeColor() {
    final command = ChangeColorCommand(_shape);
    _executeCommand(command);
  }

  void _changeHeight() {
    final command = ChangeHeightCommand(_shape);
    _executeCommand(command);
  }

  void _changeWidth() {
    final command = ChangeWidthCommand(_shape);
    _executeCommand(command);
  }

  void _executeCommand(Command command) => setState(() {
        command.execute();
        _commandHistory.add(command);
      });

  void _undo() => setState(() => _commandHistory.undo());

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
            ShapeContainer(
              shape: _shape,
            ),
            const SizedBox(height: LayoutConstants.spaceM),
            PlatformButton(
              materialColor: Colors.black,
              materialTextColor: Colors.white,
              onPressed: _changeColor,
              text: 'Change color',
            ),
            PlatformButton(
              materialColor: Colors.black,
              materialTextColor: Colors.white,
              onPressed: _changeHeight,
              text: 'Change height',
            ),
            PlatformButton(
              materialColor: Colors.black,
              materialTextColor: Colors.white,
              onPressed: _changeWidth,
              text: 'Change width',
            ),
            const Divider(),
            PlatformButton(
              materialColor: Colors.black,
              materialTextColor: Colors.white,
              onPressed: _commandHistory.isEmpty ? null : _undo,
              text: 'Undo',
            ),
            const SizedBox(height: LayoutConstants.spaceM),
            Row(
              children: <Widget>[
                CommandHistoryColumn(
                  commandList: _commandHistory.commandHistoryList,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
```
