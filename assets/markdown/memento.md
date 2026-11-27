## مخطط الكلاس

![مخطط كلاس الذكرى](resource:assets/images/memento/memento.png)

## التنفيذ

### مخطط الكلاس

مخطط الكلاس اللي تحت بيوضّح تنفيذ نمط التصميم **الذكرى**.

![مخطط تنفيذ كلاس الذكرى](resource:assets/images/memento/memento_implementation.png)

`ICommand` بيعرّف واجهة مشتركة للأمر المحدد:

- `execute()` - بينفّذ الأمر؛
- `undo()` - بيلغي الأمر ويرجّع الحالة للقطة (snapshot) السابقة منها.

`RandomisePropertiesCommand` أمر ملموس بينفّذ الكلاس المجرّد `ICommand` ودوالاته.

`CommandHistory` كلاس بسيط بيخزّن قائمة بالأوامر اللي اتنفّذت (`commandList`) وبيوفّر دوالات عشان يضيف أمر جديد لقائمة سجل الأوامر (`add()`) ويلغي آخر أمر منها (`undo()`).

`IMemento` بيعرّف واجهة مشتركة لكلاس الذكرى المحدد:

- `getState()` - بيرجّع لقطة من الحالة الداخلية لصاحبها (originator).

`Memento` كلاس بيشتغل كلقطة من الحالة الداخلية لصاحبها، متخزّنة في خاصية `state` وبرجّعها عن طريق ميثود `getState()`.

`Shape` كلاس بيانات بسيط بيستخدم كحالة داخلية لصاحبها. بيخزّن كذا خاصية بتعرّف الشكل المعروض في الـ UI: `color` و`height` و`width`.

`Originator` - كلاس بسيط فيه حالته الداخلية، وبيحفظ لقطة منها في كائن `Memento` باستخدام ميثود `createMemento()`. كمان ممكن نستعيد حالة صاحبها من كائن `Memento` المُعطى باستخدام ميثود `restore()`.

`MementoExample` بيهيّئ ويحتوي على كائنين `CommandHistory` و`Originator`. وكمان المكوّن ده فيه ويدجت `PlatformButton` مسند له أمر `RandomisePropertiesCommand`. لما الزر يتضغط، الأمر يتنفّذ ويتضاف لقائمة سجل الأوامر المخزّنة في كائن `CommandHistory`.

### Shape

كلاس بسيط لتخزين معلومات عن الشكل: لونه وارتفاعه وعرضه. وكمان الكلاس ده فيه كذا كونستراكتور:

- `Shape()` - كونستراكتور أساسي لإنشاء كائن شكل بالقيم المُعطاة؛
- `Shape.initial()` - كونستراكتور باسم لإنشاء كائن شكل بقيم ابتدائية معرّفة مسبقاً؛
- `Shape.copy()` - كونستراكتور باسم لإنشاء كائن شكل كنسخة من قيمة `Shape` المُعطاة.

```dart
class Shape {
  Shape.initial()
      : color = Colors.black,
        height = 150.0,
        width = 150.0;

  Shape.copy(Shape shape)
      : color = shape.color,
        height = shape.height,
        width = shape.width;

  Color color;
  double height;
  double width;
}
```

### ICommand

واجهة بعرّف دوالات لازم كلاسات الأوامر المحددة تنفّذها.

```dart
abstract interface class ICommand {
  void execute();
  void undo();
}
```

### RandomisePropertiesCommand

تنفيذ محدد للأمر بيحط كل خصائص كائن `Shape` المخزّن في `Originator` بقيم عشوائية. وكمان الكلاس بينفّذ عملية `undo`.

```dart
class RandomisePropertiesCommand implements ICommand {
  RandomisePropertiesCommand(this.originator)
      : _backup = originator.createMemento();

  final Originator originator;
  final IMemento _backup;

  @override
  void execute() {
    final shape = originator.state;

    shape.color = Color.fromRGBO(
      random.integer(255),
      random.integer(255),
      random.integer(255),
      1.0,
    );
    shape.height = random.integer(150, min: 50).toDouble();
    shape.width = random.integer(150, min: 50).toDouble();
  }

  @override
  void undo() => originator.restore(_backup);
}
```

### CommandHistory

كلاس بسيط بيخزّن قائمة بالأوامر اللي اتنفّذت. وكمان الكلاس ده بيوفّر جيتر `isEmpty` بيرجّع true لو قائمة سجل الأوامر فاضية. ممكن نضيف أمر جديد للقائمة بميثود `add()`، وممكن نلغي آخر أمر بميثود `undo()` (لو القائمة مش فاضية).

```dart
class CommandHistory {
  final _commandList = ListQueue<ICommand>();

  bool get isEmpty => _commandList.isEmpty;

  void add(ICommand command) => _commandList.add(command);

  void undo() {
    if (_commandList.isEmpty) return;

    _commandList.removeLast().undo();
  }
}
```

### IMemento

واجهة بعرّف ميثود `getState()` اللي لازم كلاس الذكرى المحدد ينفّذها.

```dart
abstract interface class IMemento {
  Shape getState();
}
```

### Memento

تنفيذ لواجهة `IMemento` بيخزّن لقطة من الحالة الداخلية لـ`Originator` (كائن `Shape`). والـ `Originator` بيوصل للحالة عن طريق ميثود `getState()`.

```dart
class Memento implements IMemento {
  Memento(Shape shape) : _state = Shape.copy(shape);

  final Shape _state;

  @override
  Shape getState() => _state;
}
```

### Originator

كلاس بيعرّف ميثود `createMemento()` عشان يحفظ حالته الداخلية الحالية في كائن `Memento`.

```dart
class Originator {
  Originator() : state = Shape.initial();

  Shape state;

  IMemento createMemento() => Memento(state);

  void restore(IMemento memento) => state = memento.getState();
}
```

### مثال

`MementoExample` فيه كائنين `CommandHistory` و`Originator`. وكمان الويدجت ده فيه مكوّن `PlatformButton` بيستخدم `RandomisePropertiesCommand` عشان يعمل قيم خصائص الشكل عشوائية. بعد ما الأمر يتنفّذ، يتضاف لقائمة سجل الأوامر المخزّنة في كائن `CommandHistory`. لو السجل مش فاضي، زر `Undo` هيبقى مفعّل وممكن نلغي آخر أمر.

زي ما تشوف في المثال ده، كود العميل (عناصر الـ UI، سجل الأوامر، إلخ) مش مرتبط بأي كلاس أمر معيّن، لأنه بيتعامل معاه عن طريق واجهة `ICommand`.

وبالإضافة للي نمط الأمر بيقدّمه للمثال ده، نمط الذكرى بيضيف طبقة إضافية لحالة المثال. الحالة متخزّنة جوه كائن Originator، والأمر نفسه ما بيغيّرش الحالة مباشرة لكن عن طريق الـ Originator. كمان النسخة الاحتياطية (لقطة الحالة) المخزّنة جوه الأمر هي كائن Memento مش الحالة نفسها (كائن Shape) - ولما نستعيد الحالة (يتعمل undo للأمر)، الأمر المحدد بيستدعي ميثود restore على الـ Originator اللي بيرجّع حالته الداخلية للقيمة المخزّنة في اللقطة. فده بيخلّينا نستعيد كذا قيمة خاصية (كائن حالة كامل ومعقّد) في طلب واحد، والحالة نفسها منفصلة تماماً عن كود الأمر أو منطق الـ UI.

```dart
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
        padding: const EdgeInsets.symmetric(
          horizontal: LayoutConstants.paddingL,
        ),
        child: Column(
          children: <Widget>[
            ShapeContainer(
              shape: _originator.state,
            ),
            const SizedBox(height: LayoutConstants.spaceM),
            PlatformButton(
              materialColor: Colors.black,
              materialTextColor: Colors.white,
              onPressed: _randomiseProperties,
              text: 'Randomise properties',
            ),
            const Divider(),
            PlatformButton(
              materialColor: Colors.black,
              materialTextColor: Colors.white,
              onPressed: _commandHistory.isEmpty ? null : _undo,
              text: 'Undo',
            ),
            const SizedBox(height: LayoutConstants.spaceM),
          ],
        ),
      ),
    );
  }
}
```
