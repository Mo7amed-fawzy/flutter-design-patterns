## مخطط الكلاس

![مخطط كلاس النسّاخ](resource:assets/images/prototype/prototype.png)

## التنفيذ

### مخطط الكلاس

مخطط الكلاس اللي تحت بيوضّح تنفيذ نمط **النسّاخ**.

![مخطط تنفيذ نمط النسّاخ](resource:assets/images/prototype/prototype_implementation.png)

`Shape` كلاس مجرّد بيُستخدم كأساس لكل الأشكال المحددة. الكلاس فيه خاصية `color` وبيعرّف عدة ميثودز مجرّدة:

- `clone()` - بينسخ الشكل المحدد (يعمل نسخة منه)؛
- `randomiseProperties()` - بيخلّي قيم خصائص الشكل عشوائية؛
- `render()` - بيرسم الشكل. الميثود بتتستخدم في الواجهة.

`Circle` و`Rectangle` كلاسات أشكال محددة بترث من الكلاس المجرّد `Shape` وبتنفّذ ميثودزها المجرّدة.

`PrototypeExample` بيجهّز ويحتوي على عدة كائنات من `Shape`. الكائنات دي بتترسم في الواجهة باستخدام الميثود `render()`. وكمان تقدر تنسخ أشكال معيّنة بـ`clone()` وتخلّي خصائصها عشوائية بـ`randomiseProperties()`.

### Shape

كلاس مجرّد بيخزّن لون الشكل وبيعرّف عدة ميثودز مجرّدة. وزيادة على كده، الكلاس ده فيه أكتر من كونستركتور:

- `Shape()` - كونستركتور أساسي لإنشاء كائن شكل باللون اللي يتم تمريره؛
- `Shape.clone()` - كونستركتور باسم لإنشاء كائن شكل كنسخة من قيمة `Shape` اللي اتمرّرت.

```dart
abstract class Shape {
  Shape(this.color);

  Shape.clone(Shape source) : color = source.color;

  Color color;

  Shape clone();
  void randomiseProperties();
  Widget render();
}
```

### الأشكال

- `Circle` - كلاس محدد بيعرّف شكل الدائرة. الكلاس بيعرّف خاصية `radius`، وبيورث من كلاس `Shape` وينفّذ ميثودزه المجرّدة `clone()` و`randomiseProperties()` و`render()`.

```dart
class Circle extends Shape {
  Circle(super.color, this.radius);

  Circle.initial([super.color = Colors.black]) : radius = 50.0;

  Circle.clone(Circle super.source)
      : radius = source.radius,
        super.clone();

  double radius;

  @override
  Shape clone() => Circle.clone(this);

  @override
  void randomiseProperties() {
    color = Color.fromRGBO(
      random.integer(255),
      random.integer(255),
      random.integer(255),
      1.0,
    );
    radius = random.integer(50, min: 25).toDouble();
  }

  @override
  Widget render() {
    return SizedBox(
      height: 120.0,
      child: Center(
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 500),
          height: 2 * radius,
          width: 2 * radius,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
          ),
          child: const Icon(
            Icons.star,
            color: Colors.white,
          ),
        ),
      ),
    );
  }
}
```

- `Rectangle` - كلاس محدد بيعرّف شكل المستطيل. الكلاس بيعرّف خاصيتي `height` و`width`، وبيورث من كلاس `Shape` وينفّذ ميثودزه المجرّدة `clone()` و`randomiseProperties()` و`render()`.

```dart
class Rectangle extends Shape {
  Rectangle(super.color, this.height, this.width);

  Rectangle.initial([super.color = Colors.black])
      : height = 100.0,
        width = 100.0;

  Rectangle.clone(Rectangle super.source)
      : height = source.height,
        width = source.width,
        super.clone();

  double height;
  double width;

  @override
  Shape clone() => Rectangle.clone(this);

  @override
  void randomiseProperties() {
    color = Color.fromRGBO(
      random.integer(255),
      random.integer(255),
      random.integer(255),
      1.0,
    );
    height = random.integer(100, min: 50).toDouble();
    width = random.integer(100, min: 50).toDouble();
  }

  @override
  Widget render() {
    return SizedBox(
      height: 120.0,
      child: Center(
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 500),
          height: height,
          width: width,
          decoration: BoxDecoration(
            color: color,
          ),
          child: const Icon(
            Icons.star,
            color: Colors.white,
          ),
        ),
      ),
    );
  }
}
```

### مثال

`PrototypeExample` فيه كائنين من `Shape` - `Circle` و`Rectangle`. لما تضغط زرار `Randomise properties`، قيم خصائص الشكل بتتخلّى عشوائية (يعني الميثود `randomiseProperties()` بتتنادى على الشكل). ولو ضغطت زرار `Clone`، الميثود `clone()` بتتنادى على الشكل ويتعمل نسخة منه بنفس قيم كل الخصائص بالظبط.

`PrototypeExample` مش فارق معاه نوع الشكل المحدد طول ما بيورث من الكلاس المجرّد `Shape` وينفّذ كل ميثودزه المجرّدة. عشان كده تقدر تنادي `clone()` على أي شكل، وكل خصائصه بتتنقل للنسخة حتى لو الخصائص مختلفة من شكل لشكل - زي الدائرة اللي عندها خاصية `radius` بس واللي بتكون مخصصة ليها، في حين إن المستطيل عنده خاصيتين مختلفتين - `height` و`width`.

```dart
class PrototypeExample extends StatefulWidget {
  const PrototypeExample();

  @override
  _PrototypeExampleState createState() => _PrototypeExampleState();
}

class _PrototypeExampleState extends State<PrototypeExample> {
  final _circle = Circle.initial();
  final _rectangle = Rectangle.initial();

  Shape? _circleClone;
  Shape? _rectangleClone;

  void _randomiseCircleProperties() => setState(
        () => _circle.randomiseProperties(),
      );

  void _cloneCircle() => setState(() => _circleClone = _circle.clone());

  void _randomiseRectangleProperties() => setState(
        () => _rectangle.randomiseProperties(),
      );

  void _cloneRectangle() => setState(
        () => _rectangleClone = _rectangle.clone(),
      );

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
            ShapeColumn(
              shape: _circle,
              shapeClone: _circleClone,
              onClonePressed: _cloneCircle,
              onRandomisePropertiesPressed: _randomiseCircleProperties,
            ),
            const Divider(),
            ShapeColumn(
              shape: _rectangle,
              shapeClone: _rectangleClone,
              onClonePressed: _cloneRectangle,
              onRandomisePropertiesPressed: _randomiseRectangleProperties,
            ),
          ],
        ),
      ),
    );
  }
}
```
