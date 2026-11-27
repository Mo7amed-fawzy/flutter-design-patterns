## مخطط الكلاس

![مخطط كلاس الاستراتيجية](resource:assets/images/strategy/strategy.png)

## التنفيذ

### مخطط الكلاس

مخطط الكلاس اللي تحت بيوضّح تنفيذ نمط **الاستراتيجية**.

![مخطط تنفيذ نمط الاستراتيجية](resource:assets/images/strategy/strategy_implementation.png)

`IShippingCostsStrategy` بيعرّف واجهة مشتركة لكل الاستراتيجيات المحددة:

- `label` - عنوان نصي للاستراتيجية بيُستخدم في الواجهة؛
- `calculate()` - ميثود لحساب تكلفة الشحن للطلب. بتستخدم معلومات من كائن كلاس Order اللي اتمرّر كبارامتر.

`InStorePickupStrategy` و`ParcelTerminalShippingStrategy` و`PriorityShippingStrategy` تنفيذات محددة للواجهة `IShippingCostsStrategy`. كل استراتيجية بتوفّر خوارزمية معيّنة لحساب تكلفة الشحن ومعرّفة جوّه الميثود `calculate()`.

ويدجت `StrategyExample` بيخزّن كل استراتيجيات حساب تكلفة الشحن المختلفة في المتغيّر `shippingCostsStrategyList`.

### IShippingCostsStrategy

واجهة بعرّف ميثودز وخصائص لازم كل الخوارزميات المدعومة تنفّذها.

```
abstract interface class IShippingCostsStrategy {
  late String label;
  double calculate(Order order);
}
```

### تنفيذات محددة للواجهة `IShippingCostsStrategy`

- `InStorePickupStrategy` - بينفّذ استراتيجية الشحن اللي بيتطلب من العميل يستلم الطلب من المحل. عشان كده مفيش تكاليف شحن والميثود `calculate()` بترجّع 0.

```dart
class InStorePickupStrategy implements IShippingCostsStrategy {
  @override
  String label = 'In-store pickup';

  @override
  double calculate(Order order) => 0.0;
}
```

- `ParcelTerminalShippingStrategy` - بينفّذ استراتيجية الشحن لما الطلب يتوصّل عبر خدمة نقاط استلام الطرود. لما بنستخدم نقاط الطرود، كل صنف في الطلب بيتشحن لوحده وتكلفة الشحن بتعتمد على حجم الطرد. وسعر الشحن النهائي بيتحسب بجمع تكاليف الشحن لكل صنف على حدة.

```dart
class ParcelTerminalShippingStrategy implements IShippingCostsStrategy {
  @override
  String label = 'Parcel terminal shipping';

  @override
  double calculate(Order order) => order.items.fold<double>(
        0.0,
        (sum, item) => sum + _getOrderItemShippingPrice(item),
      );

  double _getOrderItemShippingPrice(OrderItem orderItem) =>
      switch (orderItem.packageSize) {
        PackageSize.S => 1.99,
        PackageSize.M => 2.49,
        PackageSize.L => 2.99,
        PackageSize.XL => 3.49,
      };
}
```

- `PriorityShippingStrategy` - بينفّذ استراتيجية الشحن اللي ليها تكلفة ثابتة للطلب الواحد. في الحالة دي الميثود `calculate()` بترجّع سعر محدد وهو 9.99.

```dart
class PriorityShippingStrategy implements IShippingCostsStrategy {
  @override
  String label = 'Priority shipping';

  @override
  double calculate(Order order) => 9.99;
}
```

### Order

كلاس بسيط لتخزين معلومات الطلب. كلاس `Order` فيه قائمة بأصناف الطلب، وبيوفّر ميثود تضيف `OrderItem` جديد للطلب، وكمان بيعرّف getter اسمه `price` بيرجّع السعر الإجمالي للطلب (من غير الشحن).

```dart
class Order {
  final List<OrderItem> items = [];

  double get price =>
      items.fold(0.0, (sum, orderItem) => sum + orderItem.price);

  void addOrderItem(OrderItem orderItem) => items.add(orderItem);
}
```

### OrderItem

كلاس بسيط لتخزين معلومات صنف واحد في الطلب. كلاس `OrderItem` فيه خصائص لتخزين عنوان الصنف وسعره وحجم الطرد. والكلاس كمان بيعرض مصنع باسم `OrderItem.random()` بيسمح بإنشاء/توليد `OrderItem` بقيم خصائص عشوائية.

```dart
class OrderItem {
  const OrderItem({
    required this.title,
    required this.price,
    required this.packageSize,
  });

  final String title;
  final double price;
  final PackageSize packageSize;

  factory OrderItem.random() {
    const packageSizeList = PackageSize.values;

    return OrderItem(
      title: faker.lorem.word(),
      price: random.integer(100, min: 5) - 0.01,
      packageSize: packageSizeList[random.integer(packageSizeList.length)],
    );
  }
}
```

### PackageSize

نوع خاص من الكلاسات - `enumeration` - عشان يعرّف أحجام الطرد المختلفة لصنف الطلب.

```dart
enum PackageSize {
  S,
  M,
  L,
  XL,
}
```

### مثال

- `StrategyExample` - بينفّذ ويدجت المثال لنمط الاستراتيجية. فيه قائمة باستراتيجيات شحن مختلفة (`shippingCostsStrategyList`) وبيقدّمها لويدجت `ShippingOptions` اللي بيتم اختيار فيها فهرس استراتيجية معيّنة عن طريق تحفيز الميثود `setSelectedStrategyIndex()`. وبعدين الاستراتيجية المختارة بتتحقن في ويدجت `OrderSummary` اللي بيحسب فيه السعر النهائي للطلب.

```dart
class StrategyExample extends StatefulWidget {
  const StrategyExample();

  @override
  _StrategyExampleState createState() => _StrategyExampleState();
}

class _StrategyExampleState extends State<StrategyExample> {
  final List<IShippingCostsStrategy> _shippingCostsStrategyList = [
    InStorePickupStrategy(),
    ParcelTerminalShippingStrategy(),
    PriorityShippingStrategy(),
  ];
  var _selectedStrategyIndex = 0;
  var _order = Order();

  void _addToOrder() => setState(() => _order.addOrderItem(OrderItem.random()));

  void _clearOrder() => setState(() => _order = Order());

  void _setSelectedStrategyIndex(int? index) {
    if (index == null) return;

    setState(() => _selectedStrategyIndex = index);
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
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            OrderButtons(
              onAdd: _addToOrder,
              onClear: _clearOrder,
            ),
            const SizedBox(height: LayoutConstants.spaceM),
            Column(
              children: <Widget>[
                if (_order.items.isEmpty)
                  Text(
                    'Your order is empty',
                    style: Theme.of(context).textTheme.titleLarge,
                  )
                else
                  OrderItemsTable(orderItems: _order.items),
                const SizedBox(height: LayoutConstants.spaceM),
                ShippingOptions(
                  selectedIndex: _selectedStrategyIndex,
                  shippingOptions: _shippingCostsStrategyList,
                  onChanged: _setSelectedStrategyIndex,
                ),
                OrderSummary(
                  shippingCostsStrategy:
                      _shippingCostsStrategyList[_selectedStrategyIndex],
                  order: _order,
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

- `ShippingOptions` - بيتولّي اختيار استراتيجية الشحن المحددة. الويدجت بيوفّر عنصر قائمة بزرار اختيار (radio) لكل استراتيجية في القائمة `shippingOptions`. بعد اختيار استراتيجية معيّنة، الميثود `onChanged()` بتتنفّذ والفهرس المختار بيتبعت للويدجت الأب (`StrategyExample`). التنفيذ ده بيخلّينا نغيّر استراتيجية حساب تكلفة الشحن أثناء التشغيل.

```dart
class ShippingOptions extends StatelessWidget {
  final List<IShippingCostsStrategy> shippingOptions;
  final int selectedIndex;
  final ValueChanged<int?> onChanged;

  const ShippingOptions({
    required this.shippingOptions,
    required this.selectedIndex,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(LayoutConstants.paddingM),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              'Select shipping type:',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            for (final (i, option) in shippingOptions.indexed)
              RadioListTile<int>(
                title: Text(option.label),
                value: i,
                groupValue: selectedIndex,
                onChanged: onChanged,
                dense: true,
                activeColor: Colors.black,
              ),
          ],
        ),
      ),
    );
  }
}
```

- `OrderSummary` - بيستخدم استراتيجية الشحن المحقونة من نوع `IShippingCostsStrategy` لحساب السعر النهائي للطلب. الويدجت مش فارق معاه غير نوع استراتيجية الشحن، مش تنفيذها المحدد. عشان كده نقدر نقدّم استراتيجيات مختلفة لحساب تكلفة الشحن من نوع `IShippingCostsStrategy` من غير أي تغيير في الواجهة.

```dart
class OrderSummary extends StatelessWidget {
  final Order order;
  final IShippingCostsStrategy shippingCostsStrategy;

  const OrderSummary({
    required this.order,
    required this.shippingCostsStrategy,
  });

  double get shippingPrice => shippingCostsStrategy.calculate(order);
  double get total => order.price + shippingPrice;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(LayoutConstants.paddingM),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              'Order summary',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const Divider(),
            OrderSummaryRow(
              fontFamily: 'Roboto',
              label: 'Subtotal',
              value: order.price,
            ),
            const SizedBox(height: LayoutConstants.spaceM),
            OrderSummaryRow(
              fontFamily: 'Roboto',
              label: 'Shipping',
              value: shippingPrice,
            ),
            const Divider(),
            OrderSummaryRow(
              fontFamily: 'RobotoMedium',
              label: 'Order total',
              value: total,
            ),
          ],
        ),
      ),
    );
  }
}
```
