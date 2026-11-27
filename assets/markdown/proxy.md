## مخطط الكلاس

![مخطط كلاس الوكيل](resource:assets/images/proxy/proxy.png)

## التنفيذ

### مخطط الكلاس

مخطط الكلاس اللي تحت بيوضّح تنفيذ نمط **الوكيل**.

![مخطط تنفيذ نمط الوكيل](resource:assets/images/proxy/proxy_implementation.png)

كلاس `Customer` بيُستخدم لتخزين معلومات العميل. واحدة من خصائصه هي `CustomerDetails` اللي بتخزّن بيانات إضافية عن العميل زي الإيميل والهواية والمسمى الوظيفي.

`ICustomerDetailsService` بيعرّف واجهة لخدمة بيانات العميل:

- `getCustomerDetails()` - بيرجّع بيانات العميل المحدد.

`CustomerDetailsService` هي خدمة بيانات العميل "الحقيقية" اللي بتنفّذ الواجهة `ICustomerDetailsService`.

`CustomerDetailsServiceProxy` خدمة وكيل فيها الكاش (كائن قاموس) وبيبعت الطلب لخدمة `CustomerDetailsService` الحقيقية بس لو كائن بيانات العميل مش موجود في الكاش.

`ProxyExample` بجهّز ويحتوي على كائن الوكيل بتاع خدمة بيانات العميل الحقيقية. لما المستخدم يختار إنه يشوف تفاصيل أكتر عن العميل، بتظهر نافذة حوارية وبتحمّل بيانات العميل. لو كائن البيانات موجود أصلاً في الكاش، خدمة الوكيل بترجّعه فورًا. غير كده، بيتبعت طلب لخدمة بيانات العميل الحقيقية وبيترجّع كائن البيانات منها.

### Customer

كلاس بسيط لتخزين معلومات العميل: المعرّف والاسم والتفاصيل. وكمان الكونستركتور بيولّد قيم عشوائية للمعرّف والاسم لما بيعمل تهيئة لكائن العميل.

```dart
class Customer {
  Customer()
      : id = faker.guid.guid(),
        name = faker.person.name();

  final String id;
  final String name;
  CustomerDetails? details;
}
```

### CustomerDetails

كلاس بسيط لتخزين معلومات تفاصيل العميل: معرّف لربط معلومات التفاصيل بالعميل المناسب، وعنوان الإيميل، والهواية، والمسمى الحالي (المسمى الوظيفي).

```dart
class CustomerDetails {
  const CustomerDetails({
    required this.customerId,
    required this.email,
    required this.hobby,
    required this.position,
  });

  final String customerId;
  final String email;
  final String hobby;
  final String position;
}
```

### ICustomerDetailsService

واجهة بعرّف الميثود `getCustomerDetails()` اللي لازم خدمة بيانات العميل والوكيل بتاعها ينفّذوها.

```dart
abstract interface class ICustomerDetailsService {
  Future<CustomerDetails> getCustomerDetails(String id);
}
```

### CustomerDetailsService

تنفيذ محدد للواجهة `ICustomerDetailsService` - خدمة بيانات العميل الحقيقية. الميثود `getCustomerDetails()` بتحاكي سلوك الخدمة الحقيقية وبتولّد قيم عشوائية لبيانات العميل.

```dart
class CustomerDetailsService implements ICustomerDetailsService {
  const CustomerDetailsService();

  @override
  Future<CustomerDetails> getCustomerDetails(String id) => Future.delayed(
        const Duration(seconds: 2),
        () => CustomerDetails(
          customerId: id,
          email: faker.internet.email(),
          hobby: faker.sport.name(),
          position: faker.job.title(),
        ),
      );
}
```

### CustomerDetailsServiceProxy

تنفيذ محدد للواجهة `ICustomerDetailsService` - وكيل لخدمة بيانات العميل الحقيقية. قبل ما خدمة الوكيل تنادي خدمة بيانات العميل، بتشيك لو البيانات جاية ومحفوظة في الكاش. لو موجودة، كائن بيانات العميل بيرجع من الكاش، وغير كده بيتبعت طلب لخدمة العميل الحقيقية وقيمتها بتتحفظ في الكاش وترجع.

```dart
class CustomerDetailsServiceProxy implements ICustomerDetailsService {
  CustomerDetailsServiceProxy(this.service);

  final ICustomerDetailsService service;
  final Map<String, CustomerDetails> customerDetailsCache = {};

  @override
  Future<CustomerDetails> getCustomerDetails(String id) async {
    if (customerDetailsCache.containsKey(id)) return customerDetailsCache[id]!;

    final customerDetails = await service.getCustomerDetails(id);
    customerDetailsCache[id] = customerDetails;

    return customerDetails;
  }
}
```

### مثال

`ProxyExample` فيه كائن الوكيل بتاع خدمة بيانات العميل الحقيقية. لما المستخدم عايز يشوف بيانات العميل، الميثود `showDialog()` بتتنفّذ (عن طريق `showCustomerDetails()`) وبتفتح نافذة حوارية من نوع `CustomerDetailsDialog` وتبعت كائن الوكيل عبر الكونستركتور بتاعها، وكمان معلومات العميل المختار - كائن `Customer`.

```dart
class ProxyExample extends StatefulWidget {
  const ProxyExample();

  @override
  _ProxyExampleState createState() => _ProxyExampleState();
}

class _ProxyExampleState extends State<ProxyExample> {
  final _customerDetailsServiceProxy = CustomerDetailsServiceProxy(
    const CustomerDetailsService(),
  );
  final _customerList = List.generate(10, (_) => Customer());

  void _showCustomerDetails(Customer customer) => showDialog<void>(
        context: context,
        barrierDismissible: false,
        builder: (_) => CustomerDetailsDialog(
          service: _customerDetailsServiceProxy,
          customer: customer,
        ),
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
            Text(
              'Press on the list tile to see more information about the customer',
              style: Theme.of(context).textTheme.titleMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: LayoutConstants.spaceL),
            for (final customer in _customerList)
              Card(
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: Colors.grey,
                    child: Text(
                      customer.name[0],
                      style: const TextStyle(color: Colors.white),
                    ),
                  ),
                  trailing: const Icon(Icons.info_outline),
                  title: Text(customer.name),
                  onTap: () => _showCustomerDetails(customer),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
```

كلاس `CustomerDetailsDialog` بيستخدم خدمة الوكيل اللي اتبعتت له أثناء تهيئة الحالة بتاعته، وعشان كده بيحمّل بيانات العميل المختار.

```dart
class CustomerDetailsDialog extends StatefulWidget {
  const CustomerDetailsDialog({
    required this.customer,
    required this.service,
  });

  final Customer customer;
  final ICustomerDetailsService service;

  @override
  _CustomerDetailsDialogState createState() => _CustomerDetailsDialogState();
}

class _CustomerDetailsDialogState extends State<CustomerDetailsDialog> {
  @override
  void initState() {
    super.initState();

    widget.service.getCustomerDetails(widget.customer.id).then(
          (CustomerDetails customerDetails) => setState(() {
            widget.customer.details = customerDetails;
          }),
        );
  }

  void _closeDialog() => Navigator.of(context).pop();

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.customer.name),
      content: SizedBox(
        height: 200.0,
        child: widget.customer.details == null
            ? Center(
                child: CircularProgressIndicator(
                  backgroundColor: lightBackgroundColor,
                  valueColor: AlwaysStoppedAnimation<Color>(
                    Colors.black.withOpacity(0.65),
                  ),
                ),
              )
            : CustomerDetailsColumn(
                customerDetails: widget.customer.details!,
              ),
      ),
      actions: <Widget>[
        Visibility(
          visible: widget.customer.details != null,
          child: PlatformButton(
            materialColor: Colors.black,
            materialTextColor: Colors.white,
            onPressed: _closeDialog,
            text: 'Close',
          ),
        ),
      ],
    );
  }
}
```

كلاس `CustomerDetailsDialog` مش فارق معاه النوع المحدد لخدمة بيانات العميل طول ما بينفّذ الواجهة `ICustomerDetailsService`. عشان كده ممكن تستخدم طبقة كاش إضافية بإنك تبعت الطلب خلال خدمة الوكيل، وده بيحسّن أداء التطبيق بشكل عام، ويمكن كمان يوفّر بيانات شبكة ويقلّل عدد الطلبات اللي بتتبعت لخدمة بيانات العميل الحقيقية. ولو عايز تنادي خدمة بيانات العميل الحقيقية مباشرة، تقدر تبعتها ببساطة عبر كونستركتور _CustomerDetailsDialog_ - مفيش أي تغييرات إضافية مطلوبة في كود الواجهة، لأن الخدمة الحقيقية والوكيل بينفّذوا نفس الواجهة.
