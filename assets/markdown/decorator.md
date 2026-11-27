## مخطط الكلاس

![مخطط كلاس نمط المزيّن](resource:assets/images/decorator/decorator.png)

## التنفيذ

### مخطط الكلاس

مخطط الكلاس اللي تحت بيوضّح إزاي اتطبّق نمط **المزيّن**.

![مخطط كلاس تنفيذ المزيّن](resource:assets/images/decorator/decorator_implementation.png)

`Pizza` بيعرّف واجهة مشتركة للأغلفة (المزيّنات) والكائنات المغلَّفة:

- `getDescription()` - بيرجّع وصف البيتزا;
- `getPrice()` - بيرجّع سعر البيتزا.

`PizzaBase` بيمثّل كائن المكوّن اللي بينفّذ واجهة `Pizza`.

`PizzaDecorator` بيشير لكائن `Pizza` وبيمرّر له الطلبات بدوال `getDescription()` و`getPrice()`.

`Basil` و`Mozzarella` و`OliveOil` و`Oregano` و`Pecorino` و`Pepperoni` و`Sauce` هم مزيّنات ملموسة بتمدّد `PizzaDecorator` وبتغيّر سلوكه الافتراضي بإضافة وظائف/حسابات خاصة بيها.

كلاس `PizzaToppingData` بيخزّن معلومات شريحة اختيار إضافة البيتزا في الواجهة — عنوانها ولو مختارة ولا لا.

كلاس `PizzaMenu` بيوفّر دالة `getPizzaToppingsDataMap()` لجلب بيانات شرائح اختيار إضافات البيتزا. وكمان فيه دالة `getPizza()` لرجوع كائن `Pizza` محدد حسب الفهرس المختار في الواجهة أو الإضافات المختارة.

`DecoratorExample` بيهيّئ ويحتوي على كائن `PizzaMenu` عشان يجيب كائن `Pizza` المحدد حسب اختيار المستخدم في الواجهة.

### Pizza

واجهة مكوّن `Pizza` بعرّف اتفاق مشترك للمكوّن الملموس وكائنات المزيّن.

```dart
abstract interface class Pizza {
  String getDescription();
  double getPrice();
}
```

### PizzaBase

مكوّن ملموس بينفّذ دوال واجهة `Pizza`. كائن من الكلاس ده (وسلوكه) بيتزيَّن بكلاسات المزيّن المحددة.

```dart
class PizzaBase implements Pizza {
  const PizzaBase(this.description);

  final String description;

  @override
  String getDescription() => description;

  @override
  double getPrice() => 3.0;
}
```

### PizzaDecorator

كلاس مزيّن مجرّد بيحتفظ بإشارة لكلاس المكوّن وبيمرّر له الطلبات.

```dart
abstract class PizzaDecorator implements Pizza {
  const PizzaDecorator(this.pizza);

  final Pizza pizza;

  @override
  String getDescription() => pizza.getDescription();

  @override
  double getPrice() => pizza.getPrice();
}
```

### مزيّنات البيتزا الملموسة

`Basil` و`Mozzarella` و`OliveOil` و`Oregano` و`Pecorino` و`Pepperoni` و`Sauce` هم كلاسات مزيّن ملموسة لمكوّن `Pizza`. كل كلاس منهم بيلفّ كائن البيتزا وبيضيف قيمة للسعر النهائي في دالة `getPrice()`، وكمان بيطوّل وصف البيتزا النهائي في دالة `getDescription()`.

```dart
class Basil extends PizzaDecorator {
  const Basil(super.pizza);

  @override
  String getDescription() => '${pizza.getDescription()}\n- Basil';

  @override
  double getPrice() => pizza.getPrice() + 0.2;
}
```

```dart
class Mozzarella extends PizzaDecorator {
  const Mozzarella(super.pizza);

  @override
  String getDescription() => '${pizza.getDescription()}\n- Mozzarella';

  @override
  double getPrice() => pizza.getPrice() + 0.5;
}
```

```dart
class OliveOil extends PizzaDecorator {
  const OliveOil(super.pizza);

  @override
  String getDescription() => '${pizza.getDescription()}\n- Olive Oil';

  @override
  double getPrice() => pizza.getPrice() + 0.1;
}
```

```dart
class Oregano extends PizzaDecorator {
  const Oregano(super.pizza);

  @override
  String getDescription() => '${pizza.getDescription()}\n- Oregano';

  @override
  double getPrice() => pizza.getPrice() + 0.2;
}
```

```dart
class Pecorino extends PizzaDecorator {
  const Pecorino(super.pizza);

  @override
  String getDescription() => '${pizza.getDescription()}\n- Pecorino';

  @override
  double getPrice() => pizza.getPrice() + 0.7;
}
```

```dart
class Pepperoni extends PizzaDecorator {
  const Pepperoni(super.pizza);

  @override
  String getDescription() => '${pizza.getDescription()}\n- Pepperoni';

  @override
  double getPrice() => pizza.getPrice() + 1.5;
}
```

```dart
class Sauce extends PizzaDecorator {
  const Sauce(super.pizza);

  @override
  String getDescription() => '${pizza.getDescription()}\n- Sauce';

  @override
  double getPrice() => pizza.getPrice() + 0.3;
}
```

### PizzaToppingData

كلاس بسيط فيه البيانات اللي شريحة اختيار إضافة البيتزا بتستخدمها في الواجهة. البيانات مكوّنة من خاصية `label` وحالة الاختيار الحالية (لو الشريحة مختارة ولا لا) اللي تتغيّر بدالة `setSelected()`.

```dart
class PizzaToppingData {
  PizzaToppingData(this.label);

  final String label;
  bool selected = false;

  void setSelected({required bool isSelected}) => selected = isSelected;
}
```

### PizzaMenu

كلاس بسيط بيوفّر خريطة من كائنات `PizzaToppingData` بدالة `getPizzaToppingsDataMap()` لاختيار إضافات البيتزا في الواجهة. والكلاس كمان بيعرّف دالة `getPizza()` اللي بترجّع كائن `Pizza` اتبنى بكلاسات المزيّن المحددة الموجودة مسبقًا حسب وصفة البيتزا — مارجريتا، بيبروني، أو مخصصة (حسب الإضافات المختارة).

الكلاس ده — وبالتحديد دوال `getMargherita()` و`getPepperoni()` و`getCustom()` — بيمثّل الفكرة الأساسية في نمط المزيّن: كلاس مكوّن أساسي بيتعمل منه كائن وبعدين كلاسات المزيّن الملموسة بيلفّوه، فبيوسّعوه هو وسلوكه. والنتيجة إنك تقدر تستخدم كلاسات الغلاف وتضيف أو تشيل مسؤوليات من كائن في وقت التشغيل — زي ما بيحصل في دالة `getCustom()` اللي بيتختاروا فيها كلاسات المزيّن المناسبة حسب بيانات إضافات البيتزا المختارة في الواجهة.

```dart
class PizzaMenu {
  final Map<int, PizzaToppingData> _pizzaToppingsDataMap = {
    1: PizzaToppingData('Basil'),
    2: PizzaToppingData('Mozzarella'),
    3: PizzaToppingData('Olive Oil'),
    4: PizzaToppingData('Oregano'),
    5: PizzaToppingData('Pecorino'),
    6: PizzaToppingData('Pepperoni'),
    7: PizzaToppingData('Sauce'),
  };

  Map<int, PizzaToppingData> getPizzaToppingsDataMap() => _pizzaToppingsDataMap;

  Pizza getPizza(int index, Map<int, PizzaToppingData> pizzaToppingsDataMap) =>
      switch (index) {
        0 => _getMargherita(),
        1 => _getPepperoni(),
        2 => _getCustom(pizzaToppingsDataMap),
        _ => throw Exception("Index of '$index' does not exist."),
      };

  Pizza _getMargherita() {
    Pizza pizza = const PizzaBase('Pizza Margherita');
    pizza = Sauce(pizza);
    pizza = Mozzarella(pizza);
    pizza = Basil(pizza);
    pizza = Oregano(pizza);
    pizza = Pecorino(pizza);
    pizza = OliveOil(pizza);

    return pizza;
  }

  Pizza _getPepperoni() {
    Pizza pizza = const PizzaBase('Pizza Pepperoni');
    pizza = Sauce(pizza);
    pizza = Mozzarella(pizza);
    pizza = Pepperoni(pizza);
    pizza = Oregano(pizza);

    return pizza;
  }

  Pizza _getCustom(Map<int, PizzaToppingData> pizzaToppingsDataMap) {
    Pizza pizza = const PizzaBase('Custom Pizza');

    if (pizzaToppingsDataMap[1]!.selected) pizza = Basil(pizza);
    if (pizzaToppingsDataMap[2]!.selected) pizza = Mozzarella(pizza);
    if (pizzaToppingsDataMap[3]!.selected) pizza = OliveOil(pizza);
    if (pizzaToppingsDataMap[4]!.selected) pizza = Oregano(pizza);
    if (pizzaToppingsDataMap[5]!.selected) pizza = Pecorino(pizza);
    if (pizzaToppingsDataMap[6]!.selected) pizza = Pepperoni(pizza);
    if (pizzaToppingsDataMap[7]!.selected) pizza = Sauce(pizza);

    return pizza;
  }
}
```

### المثال

`DecoratorExample` فيه كائن `PizzaMenu` اللي بيُستخدم لجلب كائن `Pizza` المحدد حسب اختيار المستخدم. وكل المنطق المتعلق بنمط المزيّن وتنفيذه مجمّع في كلاس `PizzaMenu`، وويدجت `DecoratorExample` بيستخدمه بس لجلب البيانات اللي هتتعرض في الواجهة.

```dart
class DecoratorExample extends StatefulWidget {
  const DecoratorExample();

  @override
  _DecoratorExampleState createState() => _DecoratorExampleState();
}

class _DecoratorExampleState extends State<DecoratorExample> {
  final pizzaMenu = PizzaMenu();

  late final Map<int, PizzaToppingData> _pizzaToppingsDataMap;
  late Pizza _pizza;
  var _selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    _pizzaToppingsDataMap = pizzaMenu.getPizzaToppingsDataMap();
    _pizza = pizzaMenu.getPizza(0, _pizzaToppingsDataMap);
  }

  void _onSelectedIndexChanged(int? index) {
    _setSelectedIndex(index!);
    _setSelectedPizza(index);
  }

  void _setSelectedIndex(int index) => setState(() => _selectedIndex = index);

  void _onCustomPizzaChipSelected(int index, bool? selected) {
    _setChipSelected(index, selected!);
    _setSelectedPizza(_selectedIndex);
  }

  void _setChipSelected(int index, bool selected) => setState(() {
        _pizzaToppingsDataMap[index]!.setSelected(isSelected: selected);
      });

  void _setSelectedPizza(int index) => setState(() {
        _pizza = pizzaMenu.getPizza(index, _pizzaToppingsDataMap);
      });

  @override
  Widget build(BuildContext context) {
    return ScrollConfiguration(
      behavior: const ScrollBehavior(),
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(
          horizontal: LayoutConstants.paddingL,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                Text(
                  'Select your pizza:',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ],
            ),
            PizzaSelection(
              selectedIndex: _selectedIndex,
              onChanged: _onSelectedIndexChanged,
            ),
            if (_selectedIndex == 2)
              CustomPizzaSelection(
                pizzaToppingsDataMap: _pizzaToppingsDataMap,
                onSelected: _onCustomPizzaChipSelected,
              ),
            PizzaInformation(
              pizza: _pizza,
            ),
          ],
        ),
      ),
    );
  }
}
```
