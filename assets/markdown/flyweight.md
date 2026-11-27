## مخطط الكلاس

![مخطط كلاس وزن خفيف](resource:assets/images/flyweight/flyweight.png)

## التنفيذ

### مخطط الكلاس

مخطط الكلاس اللي تحت بيوضّح تنفيذ نمط التصميم **وزن خفيف**:

![مخطط تنفيذ كلاس وزن خفيف](resource:assets/images/flyweight/flyweight_implementation.png)

`ShapeType` كلاس تعداد بيعرّف أنواع الأشكال الممكنة - دايرة ومربع.

`IPositionedShape` بيعرّف واجهة مشتركة لكلاسات الأشكال المحددة:

- `render()` - بيرسم الشكل - بيرجّع ويدجت الشكل في مكانه. كمان الحالة **الخارجية** (إحداثيات x وy) بتمرّ للميثود عشان الشكل يترسم في المكان بالظبط.

`Circle` و`Square` كلاسات ملموسة للأشكال ذات الموضع بتنفّذ واجهة `IPositionedShape`. وكل شكل من دول عنده حالة **داخلية** خاصة: الدايرة بتعرّف خاصيّات `color` و`diameter`، أما المربع ففيه خاصيّات `color` و`width` وجيتر `height` بيرجّع نفس قيمة `width`.

`ShapeFactory` كلاس مصنع بسيط بينشئ ويرجّع كائن شكل محدد عن طريق ميثود `createShape()` لما نديه `ShapeType`.

`ShapeFlyweightFactory` مصنع وزن خفيف فيه خريطة بكائنات الوزن الخفيف - `shapesMap`. لما نطلب وزن خفيف محدد عن طريق ميثود `getShape()`، المصنع بيتأكد إن كان موجود في الخريطة ويرجّعه منها. لو مش موجود، نسخة جديدة من الشكل تتعمل باستخدام `ShapeFactory` وتتخزّن في الخريطة عشان نستخدمها بعدين.

`FlyweightExample` بيهيّئ ويحتوي على كائن `ShapeFlyweightFactory`. كمان فيه قائمة بالأشكال ذات الموضع - `shapesList` - اتبنت باستخدام `ShapeFlyweightFactory` وكائنات الأشكال ذات الموضع بتاعة الوزن الخفيف.

### ShapeType

نوع خاص من الكلاسات - `enumeration` - لتعريف أنواع الأشكال المختلفة.

```dart
enum ShapeType {
  circle,
  square,
}
```

### IPositionedShape

واجهة بتعرّف ميثود `render()` اللي لازم كلاسات الأشكال الملموسة تنفّذها.

```dart
abstract interface class IPositionedShape {
  Widget render(double x, double y);
}
```

### الأشكال الملموسة

- `Circle` - تنفيذ محدد لواجهة `IPositionedShape` بيمثّل شكل الدايرة.

```dart
class Circle implements IPositionedShape {
  const Circle({
    required this.color,
    required this.diameter,
  });

  final Color color;
  final double diameter;

  @override
  Widget render(double x, double y) {
    return Positioned(
      left: x,
      bottom: y,
      child: Container(
        height: diameter,
        width: diameter,
        decoration: BoxDecoration(
          color: color,
          shape: BoxShape.circle,
        ),
      ),
    );
  }
}
```

- `Square` - تنفيذ محدد لواجهة `IPositionedShape` بيمثّل شكل المربع.

```dart
class Square implements IPositionedShape {
  const Square({
    required this.color,
    required this.width,
  });

  final Color color;
  final double width;

  double get _height => width;

  @override
  Widget render(double x, double y) {
    return Positioned(
      left: x,
      bottom: y,
      child: Container(
        height: _height,
        width: width,
        color: color,
      ),
    );
  }
}
```

### ShapeFactory

كلاس مصنع بسيط بيعرّف ميثود `createShape()` عشان ينشئ شكل ملموس لما نديه نوعه.

```dart
class ShapeFactory {
  const ShapeFactory();

  IPositionedShape createShape(ShapeType shapeType) => switch (shapeType) {
        ShapeType.circle => Circle(
            color: Colors.red.withOpacity(0.2),
            diameter: 10.0,
          ),
        ShapeType.square => Square(
            color: Colors.blue.withOpacity(0.2),
            width: 10.0,
          ),
      };
}
```

### ShapeFlyweightFactory

كلاس مصنع وزن خفيف بيتتبّع كل كائنات الوزن الخفيف وينشئها لو محتاجينها.

```dart
class ShapeFlyweightFactory {
  ShapeFlyweightFactory({
    required this.shapeFactory,
  });

  final ShapeFactory shapeFactory;
  final Map<ShapeType, IPositionedShape> shapesMap = {};

  IPositionedShape getShape(ShapeType shapeType) {
    if (!shapesMap.containsKey(shapeType)) {
      shapesMap[shapeType] = shapeFactory.createShape(shapeType);
    }

    return shapesMap[shapeType]!;
  }

  int getShapeInstancesCount() => shapesMap.length;
}
```

### مثال

`FlyweightExample` بيهيّئ ويحتوي على كائن كلاس `ShapeFlyweightFactory`. وكمان، عشان نوضّح الفكرة، كلاس `ShapeFactory` اتهيّأ هنا كمان. حسب الاختيار، بنستخدم إما `ShapeFactory` أو `ShapeFlyweightFactory` عشان نملأ قائمة بكائنات `IPositionedShape` اللي بتترسم في خلفية شاشة المثال.

مع `ShapeFlyweightFactory`، العميل - ويدجت `FlyweightExample` - مش مهمّه إنشاء أو إدارة كائنات الوزن الخفيف. كائنات `IPositionedShape` بطلبوها من المصنع بتمرير `ShapeType`، ومصنع الوزن الخفيف بيحتفظ بنسخ الأشكال المطلوبة كلها عنده، وبرجّع بس إشارات ليها. فبيمكننا ننشئ نسخة واحدة بس من كل نوع شكل ونعيد استخدامها لما نحتاجها.

```dart
class FlyweightExample extends StatefulWidget {
  const FlyweightExample();

  @override
  _FlyweightExampleState createState() => _FlyweightExampleState();
}

class _FlyweightExampleState extends State<FlyweightExample> {
  static const shapesCount = 1000;

  final shapeFactory = const ShapeFactory();

  late final ShapeFlyweightFactory _shapeFlyweightFactory;
  late List<IPositionedShape> _shapesList;

  var _shapeInstancesCount = 0;
  var _useFlyweightFactory = false;

  @override
  void initState() {
    super.initState();

    _shapeFlyweightFactory = ShapeFlyweightFactory(shapeFactory: shapeFactory);

    _buildShapesList();
  }

  void _buildShapesList() {
    var shapeInstancesCount = 0;
    _shapesList = <IPositionedShape>[];

    for (var i = 0; i < shapesCount; i++) {
      final shapeType = _getRandomShapeType();
      final shape = _useFlyweightFactory
          ? _shapeFlyweightFactory.getShape(shapeType)
          : shapeFactory.createShape(shapeType);

      shapeInstancesCount++;
      _shapesList.add(shape);
    }

    setState(() {
      _shapeInstancesCount = _useFlyweightFactory
          ? _shapeFlyweightFactory.getShapeInstancesCount()
          : shapeInstancesCount;
    });
  }

  ShapeType _getRandomShapeType() {
    const values = ShapeType.values;

    return values[Random().nextInt(values.length)];
  }

  void _toggleUseFlyweightFactory(bool value) {
    setState(() => _useFlyweightFactory = value);

    _buildShapesList();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: <Widget>[
        for (final shape in _shapesList) PositionedShapeWrapper(shape: shape),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            SwitchListTile.adaptive(
              title: const Text(
                'Use flyweight factory',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              activeColor: Colors.black,
              value: _useFlyweightFactory,
              onChanged: _toggleUseFlyweightFactory,
            ),
          ],
        ),
        Center(
          child: Text(
            'Shape instances count: $_shapeInstancesCount',
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
        ),
      ],
    );
  }
}
```
