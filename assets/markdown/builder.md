## مخطط الكلاس

![مخطط كلاس نمط الباني](resource:assets/images/builder/builder.png)

## التنفيذ

### مخطط الكلاس

مخطط الكلاس اللي تحت بيوضّح إزاي اتطبّق نمط **الباني**.

![مخطط كلاس تنفيذ الباني](resource:assets/images/builder/builder_implementation.png)

`Ingredient` كلاس مجرّد بنستخدمه كأساس لكل كلاسات المكوّنات. الكلاس فيه خاصيتين `allergens` و`name`، ودوال `getAllergens()` و`getName()` لرجوع قيمهم.

فيه كلاسات مكوّنات ملموسة كتير: `BigMacBun`، `RegularBun`، `BeefPatty`، `McChickenPatty`، `BigMacSauce`، `Ketchup`، `Mayonnaise`، `Mustard`، `Onions`، `PickleSlices`، `ShreddedLettuce`، `Cheese` و`GrillSeasoning`. كلهم بيمثّلوا مكوّن معيّن في البرجر وفيه constructor افتراضي بيضبط قيم `allergens` و`name` في الكلاس الأساسي.

`Burger` كلاس بسيط بيمثّل ناتج الباني. فيه ليستة `ingredients` وخاصية `price` لتخزين القيم المناظرة. وكمان فيه دوال كتير:

- `addIngredient()` - بيضيف مكوّن للبرجر;
- `getFormattedIngredients()` - بيرجّع ليستة مكوّنات البرجر بصيغة منظّمة (مفصولة بفواصل);
- `getFormattedAllergens()` - بيرجّع ليستة مسببات الحساسية في البرجر بصيغة منظّمة (مفصولة بفواصل);
- `getFormattedPrice()` - بيرجّع سعر البرجر بصيغة منظّمة;
- `setPrice()` - بيضبط سعر البرجر.

`BurgerBuilderBase` كلاس مجرّد بنستخدمه كأساس لكل كلاسات باني البرجر. فيه خاصيتين `burger` و`price` لتخزين الناتج النهائي (البرجر) وسعره. وكمان فيه دوال بتنفيذ افتراضي:

- `createBurger()` - بيهيّئ كائن من كلاس `Burger`;
- `getBurger()` - بيرجّع نتيجة البرجر اللي اتبنى;
- `setBurgerPrice()` - بيضبط سعر كائن البرجر.

`BurgerBuilderBase` كمان فيه دوال مجرّدة لازم تتنفّذ في كلاسات باني البرجر المحددة: `addBuns()`، `addCheese()`، `addPatties()`، `addSauces()`، `addSeasoning()` و`addVegetables()`.

`BigMacBuilder` و`CheeseburgerBuilder` و`HamburgerBuilder` و`McChickenBuilder` هم بانيات ملموسة بتمدّد الكلاس المجرّد `BurgerBuilderBase` وتنفّذ دواله المجرّدة.

`BurgerMaker` هو كلاس المدير اللي بيدير عملية بناء البرجر. فيه تنفيذ محدد للباني كخاصية `burgerBuilder`، ودالة `prepareBurger()` لبناء البرجر، ودالة `getBurger()` لرجوعه. وكمان تقدر تغيّر تنفيذ الباني بدالة `changeBurgerBuilder()`.

`BuilderExample` بيهيّئ ويحتوي على كلاس `BurgerMaker`. وكمان بيشير لكل بانيات البرجر المحددة اللي تتغيّر في وقت التشغيل باختيار من القائمة في الواجهة.

### Ingredient

كلاس مجرّد بيخزّن حقلَي `allergens` و`name` وكل كلاسات المكوّنات بتمدّده.

```dart
abstract class Ingredient {
  @protected
  late List<String> allergens;
  @protected
  late String name;

  List<String> getAllergens() => allergens;

  String getName() => name;
}
```

### المكوّنات الملموسة

كلهم بيمثّلوا مكوّن معيّن بتمديد كلاس `Ingredient` وتحديد ليستة مسببات الحساسية وقيمة الاسم.

```dart
class BigMacBun extends Ingredient {
  BigMacBun() {
    name = 'Big Mac Bun';
    allergens = ['Wheat'];
  }
}
```

```dart
class RegularBun extends Ingredient {
  RegularBun() {
    name = 'Regular Bun';
    allergens = ['Wheat'];
  }
}
```

```dart
class BeefPatty extends Ingredient {
  BeefPatty() {
    name = 'Beef Patty';
    allergens = [];
  }
}
```

```dart
class McChickenPatty extends Ingredient {
  McChickenPatty() {
    name = 'McChicken Patty';
    allergens = [
      'Wheat',
      'Cooked in the same fryer that we use for Buttermilk Crispy Chicken which contains a milk allergen',
    ];
  }
}
```

```dart
class BigMacSauce extends Ingredient {
  BigMacSauce() {
    name = 'Big Mac Sauce';
    allergens = ['Egg', 'Soy', 'Wheat'];
  }
}
```

```dart
class Ketchup extends Ingredient {
  Ketchup() {
    name = 'Ketchup';
    allergens = [];
  }
}
```

```dart
class Mayonnaise extends Ingredient {
  Mayonnaise() {
    name = 'Mayonnaise';
    allergens = ['Egg'];
  }
}
```

```dart
class Mustard extends Ingredient {
  Mustard() {
    name = 'Mustard';
    allergens = [];
  }
}
```

```dart
class Onions extends Ingredient {
  Onions() {
    name = 'Onions';
    allergens = [];
  }
}
```

```dart
class PickleSlices extends Ingredient {
  PickleSlices() {
    name = 'Pickle Slices';
    allergens = [];
  }
}
```

```dart
class ShreddedLettuce extends Ingredient {
  ShreddedLettuce() {
    name = 'Shredded Lettuce';
    allergens = [];
  }
}
```

```dart
class Cheese extends Ingredient {
  Cheese() {
    name = 'Cheese';
    allergens = ['Milk', 'Soy'];
  }
}
```

```dart
class GrillSeasoning extends Ingredient {
  GrillSeasoning() {
    name = 'Grill Seasoning';
    allergens = [];
  }
}
```

### Burger

كلاس بسيط لتخزين معلومات البرجر: سعره وليستة المكوّنات اللي فيه. ودوال الكلاس زي `getFormattedIngredients()` و`getFormattedAllergens()` و`getFormattedPrice()` بترجّع القيم دي بصيغة سهلة القراءة.

```dart
class Burger {
  final List<Ingredient> _ingredients = [];
  late double _price;

  void addIngredient(Ingredient ingredient) => _ingredients.add(ingredient);

  String getFormattedIngredients() =>
      _ingredients.map((x) => x.getName()).join(', ');

  String getFormattedAllergens() => <String>{
        for (final ingredient in _ingredients) ...ingredient.getAllergens(),
      }.join(', ');

  String getFormattedPrice() => '\$${_price.toStringAsFixed(2)}';

  void setPrice(double price) => _price = price;
}
```

### BurgerBuilderBase

كلاس مجرّد بيخزّن خاصيتَي `burger` و`price`، ويعرّف دوال افتراضية لخلق/رجوع كائن البرجر وضبط سعره. وكمان الكلاس بيعرّف دوال مجرّدة لازم كلاسات باني البرجر المشتقة تنفّذها.

```dart
abstract class BurgerBuilderBase {
  @protected
  late Burger burger;
  @protected
  late double price;

  void createBurger() => burger = Burger();

  Burger getBurger() => burger;

  void setBurgerPrice() => burger.setPrice(price);

  void addBuns();
  void addCheese();
  void addPatties();
  void addSauces();
  void addSeasoning();
  void addVegetables();
}
```

### البانّون الملموسون

- `BigMacBuilder` - بيبني Big Mac بالمكوّنات دي: `BigMacBun`، `Cheese`، `BeefPatty`، `BigMacSauce`، `GrillSeasoning`، `Onions`، `PickleSlices` و`ShreddedLettuce`.

```dart
class BigMacBuilder extends BurgerBuilderBase {
  BigMacBuilder() {
    price = 3.99;
  }

  @override
  void addBuns() {
    burger.addIngredient(BigMacBun());
  }

  @override
  void addCheese() {
    burger.addIngredient(Cheese());
  }

  @override
  void addPatties() {
    burger.addIngredient(BeefPatty());
  }

  @override
  void addSauces() {
    burger.addIngredient(BigMacSauce());
  }

  @override
  void addSeasoning() {
    burger.addIngredient(GrillSeasoning());
  }

  @override
  void addVegetables() {
    burger.addIngredient(Onions());
    burger.addIngredient(PickleSlices());
    burger.addIngredient(ShreddedLettuce());
  }
}
```

- `CheeseburgerBuilder` - بيبني تشيز برجر بالمكوّنات دي: `RegularBun`، `Cheese`، `BeefPatty`، `Ketchup`، `Mustard`، `GrillSeasoning`، `Onions` و`PickleSlices`.

```dart
class CheeseburgerBuilder extends BurgerBuilderBase {
  CheeseburgerBuilder() {
    price = 1.09;
  }

  @override
  void addBuns() {
    burger.addIngredient(RegularBun());
  }

  @override
  void addCheese() {
    burger.addIngredient(Cheese());
  }

  @override
  void addPatties() {
    burger.addIngredient(BeefPatty());
  }

  @override
  void addSauces() {
    burger.addIngredient(Ketchup());
    burger.addIngredient(Mustard());
  }

  @override
  void addSeasoning() {
    burger.addIngredient(GrillSeasoning());
  }

  @override
  void addVegetables() {
    burger.addIngredient(Onions());
    burger.addIngredient(PickleSlices());
  }
}
```

- `HamburgerBuilder` - بيبني تشيز برجر بالمكوّنات دي: `RegularBun`، `BeefPatty`، `Ketchup`، `Mustard`، `GrillSeasoning`، `Onions` و`PickleSlices`. دالة `AddCheese()` مش متناسبة مع الباني ده، علشان كده التنفيذ مش متوفر (اتتخطى).

```dart
class HamburgerBuilder extends BurgerBuilderBase {
  HamburgerBuilder() {
    price = 1.0;
  }

  @override
  void addBuns() {
    burger.addIngredient(RegularBun());
  }

  @override
  void addCheese() {
    // Not needed
  }

  @override
  void addPatties() {
    burger.addIngredient(BeefPatty());
  }

  @override
  void addSauces() {
    burger.addIngredient(Ketchup());
    burger.addIngredient(Mustard());
  }

  @override
  void addSeasoning() {
    burger.addIngredient(GrillSeasoning());
  }

  @override
  void addVegetables() {
    burger.addIngredient(Onions());
    burger.addIngredient(PickleSlices());
  }
}
```

- `McChickenBuilder` - بيبني تشيز برجر بالمكوّنات دي: `RegularBun`، `McChickenPatty`، `Mayonnaise` و`ShreddedLettuce`. دالتَي `AddCheese()` و`addSeasoning()` مش مناسبين للباني ده، علشان كده التنفيذ مش متوفر (اتتخطى).

```dart
class McChickenBuilder extends BurgerBuilderBase {
  McChickenBuilder() {
    price = 1.29;
  }

  @override
  void addBuns() {
    burger.addIngredient(RegularBun());
  }

  @override
  void addCheese() {
    // Not needed
  }

  @override
  void addPatties() {
    burger.addIngredient(McChickenPatty());
  }

  @override
  void addSauces() {
    burger.addIngredient(Mayonnaise());
  }

  @override
  void addSeasoning() {
    // Not needed
  }

  @override
  void addVegetables() {
    burger.addIngredient(ShreddedLettuce());
  }
}
```

### BurgerMaker

كلاس مدير بيدير عملية بناء البرجر وبيرجّع النتيجة. تنفيذ محدد للباني بيتحقن في الكلاس عبر الـ constructor.

```dart
class BurgerMaker {
  BurgerMaker(this.burgerBuilder);

  BurgerBuilderBase burgerBuilder;

  void changeBurgerBuilder(BurgerBuilderBase burgerBuilder) {
    this.burgerBuilder = burgerBuilder;
  }

  Burger getBurger() => burgerBuilder.getBurger();

  void prepareBurger() {
    burgerBuilder.createBurger();
    burgerBuilder.setBurgerPrice();

    burgerBuilder.addBuns();
    burgerBuilder.addCheese();
    burgerBuilder.addPatties();
    burgerBuilder.addSauces();
    burgerBuilder.addSeasoning();
    burgerBuilder.addVegetables();
  }
}
```

### المثال

`BuilderExample` بيهيّئ ويحتوي على كائن من كلاس `BurgerMaker`. وكمان فيه ليستة كائنات/خيارات `BurgerMenuItem` اللي بتُستخدم لاختيار الباني المحدد من الواجهة.

كلاس المدير `BurgerMaker` مش مهتم بالتنفيذ المحدد للباني — تقدر تغيّره في وقت التشغيل فتطلع نتيجة مختلفة. وكمان التنفيذ ده بيخلّي إضافة باني جديد سهلة (طول ما بيمدّد كلاس `BurgerBuilderBase`) عشان يقدّم تمثيل مختلف لمنتج تاني من غير ما يكسر الكود الموجود.

```dart
class BuilderExample extends StatefulWidget {
  const BuilderExample();

  @override
  _BuilderExampleState createState() => _BuilderExampleState();
}

class _BuilderExampleState extends State<BuilderExample> {
  final _burgerMaker = BurgerMaker(HamburgerBuilder());
  final List<BurgerMenuItem> _burgerMenuItems = [];

  late BurgerMenuItem _selectedBurgerMenuItem;
  late Burger _selectedBurger;

  @override
  void initState() {
    super.initState();

    _burgerMenuItems.addAll([
      BurgerMenuItem(label: 'Hamburger', burgerBuilder: HamburgerBuilder()),
      BurgerMenuItem(
        label: 'Cheeseburger',
        burgerBuilder: CheeseburgerBuilder(),
      ),
      BurgerMenuItem(label: 'Big Mac\u00AE', burgerBuilder: BigMacBuilder()),
      BurgerMenuItem(
        label: 'McChicken\u00AE',
        burgerBuilder: McChickenBuilder(),
      ),
    ]);

    _selectedBurgerMenuItem = _burgerMenuItems[0];
    _selectedBurger = _prepareSelectedBurger();
  }

  Burger _prepareSelectedBurger() {
    _burgerMaker.prepareBurger();

    return _burgerMaker.getBurger();
  }

  void _onBurgerMenuItemChanged(BurgerMenuItem? selectedItem) => setState(() {
        _selectedBurgerMenuItem = selectedItem!;
        _burgerMaker.changeBurgerBuilder(selectedItem.burgerBuilder);
        _selectedBurger = _prepareSelectedBurger();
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
                  'Select menu item:',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ],
            ),
            DropdownButton(
              value: _selectedBurgerMenuItem,
              items: _burgerMenuItems
                  .map<DropdownMenuItem<BurgerMenuItem>>(
                    (BurgerMenuItem item) => DropdownMenuItem(
                      value: item,
                      child: Text(item.label),
                    ),
                  )
                  .toList(),
              onChanged: _onBurgerMenuItemChanged,
            ),
            const SizedBox(height: LayoutConstants.spaceL),
            Row(
              children: <Widget>[
                Text(
                  'Information:',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ],
            ),
            const SizedBox(height: LayoutConstants.spaceM),
            BurgerInformationColumn(burger: _selectedBurger),
          ],
        ),
      ),
    );
  }
}
```
