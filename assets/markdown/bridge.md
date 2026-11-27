## مخطط الكلاس

![مخطط كلاس نمط الجسر](resource:assets/images/bridge/bridge.png)

## التنفيذ

### مخطط الكلاس

مخطط الكلاس اللي تحت بيوضّح إزاي اتطبّق نمط **الجسر**.

![مخطط كلاس تنفيذ الجسر](resource:assets/images/bridge/bridge_implementation.png)

`EntityBase` كلاس مجرّد بنستخدمه ككلاس أساسي لكل كلاسات الكيانات. الكلاس فيه خاصية `id` وconstructor باسم `EntityBase.fromJson` عشان يحوّل كائن JSON لحقل في الكلاس.

`Customer` و`Order` كيانات ملموسة بتمدّد الكلاس المجرّد `EntityBase`. كلاس `Customer` فيه خاصيتين `name` و`email`، وconstructor باسم `Customer.fromJson` عشان يحوّل كائن JSON لحقول الكلاس، ودالة `toJson()` عشان تحوّل حقول الكلاس لكائن خريطة JSON مناظر. وكلاس `Order` فيه حقل `dishes` (ليستة الأطباق في الطلب) و`total`، مع constructor باسم `Order.fromJson` ودالة `toJson()`.

`IRepository` بيعرّف واجهة مشتركة للمستودعات:

- `getAll()` - بيرجّع كل السجلات من المستودع;
- `save()` - بيحفظ كيان من نوع `EntityBase` في المستودع.

`CustomersRepository` و`OrdersRepository` هم تنفيذات ملموسة للواجهة `IRepository`. وكلاساتهم كمان فيها خاصية تخزين من نوع `IStorage` بتتحقن في المستودع عبر الـ constructor.

`IStorage` بيعرّف واجهة مشتركة للمخازن:

- `getTitle()` - بيرجّع عنوان المخزن. الدالة بتُستخدم في الواجهة;
- `fetchAll<T>()` - بيرجّع كل السجلات من نوع `T` المخزّنة;
- `store<T>()` - بيخزّن سجل من نوع `T`.

`FileStorage` و`SqlStorage` هم تنفيذات ملموسة للواجهة `IStorage`. وكمان كلاس `FileStorage` بيستخدم كلاس `JsonHelper` ودواله الساكنة عشان يتسلسل/يفك تسلسل كائنات JSON.

`BridgeExample` بيهيّئ ويحتوي على المستودعين (العميل والطلب) اللي بيتستخدموا لجلب البيانات المناظرة. وكمان نوع التخزين بتاع كل مستودع يتغيّر لوحده بين `FileStorage` و`SqlStorage` في وقت التشغيل.

### EntityBase

كلاس مجرّد بيخزّن حقل الـ id وكل كلاسات الكيانات بتمدّده.

```dart
abstract class EntityBase {
  EntityBase() : id = faker.guid.guid();

  final String id;

  EntityBase.fromJson(Map<String, dynamic> json) : id = json['id'] as String;
}
```

### Customer

كلاس بسيط لتخزين معلومات العميل: اسمه وإيميله. وكمان الـ constructor بيولّد قيم عشوائية لما كائن Customer يتهيّئ.

```dart
class Customer extends EntityBase {
  Customer()
      : name = faker.person.name(),
        email = faker.internet.email();

  final String name;
  final String email;

  Customer.fromJson(super.json)
      : name = json['name'] as String,
        email = json['email'] as String,
        super.fromJson();

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'email': email,
      };
}
```

### Order

كلاس بسيط لتخزين معلومات الطلب: ليستة الأطباق اللي فيه والسعر الإجمالي. وكمان الـ constructor بيولّد قيم عشوائية لما كائن Order يتهيّئ.

```dart
class Order extends EntityBase {
  Order()
      : dishes = List.generate(
          random.integer(3, min: 1),
          (_) => faker.food.dish(),
        ),
        total = random.decimal(scale: 20, min: 5);

  final List<String> dishes;
  final double total;

  Order.fromJson(super.json)
      : dishes = List.from(json['dishes'] as List),
        total = json['total'] as double,
        super.fromJson();

  Map<String, dynamic> toJson() => {
        'id': id,
        'dishes': dishes,
        'total': total,
      };
}
```

### JsonHelper

كلاس مساعد بتستخدمه `FileStorage` عشان تحوّل كائنات من نوع `EntityBase` إلى كائنات JSON وتفكّهم من نص JSON.

```dart
class JsonHelper {
  const JsonHelper._();

  static String serialiseObject(EntityBase entityBase) {
    return jsonEncode(entityBase);
  }

  static T deserialiseObject<T extends EntityBase>(String jsonString) {
    final json = jsonDecode(jsonString)! as Map<String, dynamic>;

    return switch (T) {
      const (Customer) => Customer.fromJson(json) as T,
      const (Order) => Order.fromJson(json) as T,
      _ => throw Exception("Type of '$T' is not supported."),
    };
  }
}
```

### IRepository

واجهة بعرّف دوال لازم كلاسات المستودعات المشتقة تنفّذها.

```dart
abstract interface class IRepository {
  List<EntityBase> getAll();
  void save(EntityBase entityBase);
}
```

### المستودعات الملموسة

- `CustomersRepository` - تنفيذ محدد للواجهة `IRepository` لتخزين بيانات العملاء.

```dart
class CustomersRepository implements IRepository {
  const CustomersRepository(this.storage);

  final IStorage storage;

  @override
  List<EntityBase> getAll() => storage.fetchAll<Customer>();

  @override
  void save(EntityBase entityBase) {
    storage.store<Customer>(entityBase as Customer);
  }
}
```

- `OrdersRepository` - تنفيذ محدد للواجهة `IRepository` لتخزين بيانات الطلبات.

```dart
class OrdersRepository implements IRepository {
  const OrdersRepository(this.storage);

  final IStorage storage;

  @override
  List<EntityBase> getAll() => storage.fetchAll<Order>();

  @override
  void save(EntityBase entityBase) {
    storage.store<Order>(entityBase as Order);
  }
}
```

### IStorage

واجهة بعرّف دوال لازم كلاسات التخزين المشتقة تنفّذها.

```dart
abstract interface class IStorage {
  String getTitle();
  List<T> fetchAll<T extends EntityBase>();
  void store<T extends EntityBase>(T entityBase);
}
```

### المخازن الملموسة

- `FileStorage` - تنفيذ محدد للواجهة `IStorage` عشان يخزّن كائن كملف — والسلوك ده متقلَّد بتخزين الكائن كنص JSON.

```dart
class FileStorage implements IStorage {
  final Map<Type, List<String>> fileStorage = {};

  @override
  String getTitle() => 'File Storage';

  @override
  List<T> fetchAll<T extends EntityBase>() {
    if (!fileStorage.containsKey(T)) return [];

    final files = fileStorage[T]!;

    return files.map<T>((f) => JsonHelper.deserialiseObject<T>(f)).toList();
  }

  @override
  void store<T extends EntityBase>(T entityBase) {
    if (!fileStorage.containsKey(T)) fileStorage[T] = [];

    fileStorage[T]!.add(JsonHelper.serialiseObject(entityBase));
  }
}
```

- `SqlStorage` - تنفيذ محدد للواجهة `IStorage` عشان يخزّن كائن ككيان — والسلوك ده متقلَّد باستخدام بنية بيانات Map وإضافة كيانات من نفس النوع لليستة.

```dart
class SqlStorage implements IStorage {
  final Map<Type, List<EntityBase>> sqlStorage = {};

  @override
  String getTitle() => 'SQL Storage';

  @override
  List<T> fetchAll<T extends EntityBase>() =>
      sqlStorage.containsKey(T) ? sqlStorage[T]! as List<T> : [];

  @override
  void store<T extends EntityBase>(T entityBase) {
    if (!sqlStorage.containsKey(T)) sqlStorage[T] = <T>[];

    sqlStorage[T]!.add(entityBase);
  }
}
```

### المثال

`BridgeExample` فيه ليستة مخازن — نسخ من `SqlStorage` و`FileStorage`. وكمان بيهيّئ مستودعات `Customer` و`Order`. في المستودعات تقدر تبدّل نوع التخزين الملموس بتحريك `onSelectedCustomerStorageIndexChanged()` لـ `CustomersRepository` و`onSelectedOrderStorageIndexChanged()` لـ `OrdersRepository`.

المستودع الملموس مش مهتم بنوع التخزين اللي بيستخدمه طول ما التخزين بينفّذ واجهة IStorage وكل دوالها. يعني التجريد (المستودع) منفصل عن المنفِّذ (التخزين) — تقدر تغيّر التنفيذ الملموس للتخزين عند المستودع في وقت التشغيل، والمستودع مش تابع لتفاصيل تنفيذه.

```dart
class BridgeExample extends StatefulWidget {
  const BridgeExample();

  @override
  _BridgeExampleState createState() => _BridgeExampleState();
}

class _BridgeExampleState extends State<BridgeExample> {
  final _storages = [SqlStorage(), FileStorage()];

  late IRepository _customersRepository;
  late IRepository _ordersRepository;

  late List<Customer> _customers;
  late List<Order> _orders;

  var _selectedCustomerStorageIndex = 0;
  var _selectedOrderStorageIndex = 0;

  void _onSelectedCustomerStorageIndexChanged(int? index) {
    if (index == null) return;

    setState(() {
      _selectedCustomerStorageIndex = index;
      _customersRepository = CustomersRepository(_storages[index]);
      _customers = _customersRepository.getAll() as List<Customer>;
    });
  }

  void _onSelectedOrderStorageIndexChanged(int? index) {
    if (index == null) return;

    setState(() {
      _selectedOrderStorageIndex = index;
      _ordersRepository = OrdersRepository(_storages[index]);
      _orders = _ordersRepository.getAll() as List<Order>;
    });
  }

  void _addCustomer() {
    _customersRepository.save(Customer());

    setState(
      () => _customers = _customersRepository.getAll() as List<Customer>,
    );
  }

  void _addOrder() {
    _ordersRepository.save(Order());

    setState(() => _orders = _ordersRepository.getAll() as List<Order>);
  }

  @override
  void initState() {
    super.initState();

    _customersRepository =
        CustomersRepository(_storages[_selectedCustomerStorageIndex]);
    _customers = _customersRepository.getAll() as List<Customer>;

    _ordersRepository = OrdersRepository(_storages[_selectedOrderStorageIndex]);
    _orders = _ordersRepository.getAll() as List<Order>;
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
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                Text(
                  'Select customers storage:',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ],
            ),
            StorageSelection(
              storages: _storages,
              selectedIndex: _selectedCustomerStorageIndex,
              onChanged: _onSelectedCustomerStorageIndexChanged,
            ),
            PlatformButton(
              materialColor: Colors.black,
              materialTextColor: Colors.white,
              onPressed: _addCustomer,
              text: 'Add',
            ),
            if (_customers.isNotEmpty)
              CustomersDatatable(customers: _customers)
            else
              Text(
                '0 customers found',
                style: Theme.of(context).textTheme.titleSmall,
              ),
            const Divider(),
            Row(
              children: <Widget>[
                Text(
                  'Select orders storage:',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ],
            ),
            StorageSelection(
              storages: _storages,
              selectedIndex: _selectedOrderStorageIndex,
              onChanged: _onSelectedOrderStorageIndexChanged,
            ),
            PlatformButton(
              materialColor: Colors.black,
              materialTextColor: Colors.white,
              onPressed: _addOrder,
              text: 'Add',
            ),
            if (_orders.isNotEmpty)
              OrdersDatatable(orders: _orders)
            else
              Text(
                '0 orders found',
                style: Theme.of(context).textTheme.titleSmall,
              ),
          ],
        ),
      ),
    );
  }
}
```
