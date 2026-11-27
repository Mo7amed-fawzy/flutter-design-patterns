## مخطط الكلاس

![مخطط كلاس المراقب](resource:assets/images/observer/observer.png)

## التنفيذ

### مخطط الكلاس

مخطط الكلاس اللي تحت بيوضّح تنفيذ نمط **المراقب**:

![مخطط تنفيذ نمط المراقب](resource:assets/images/observer/observer_implementation.png)

`StockTicker` هو كلاس أساسي بتستخدمه كل الكلاسات المحددة بتاعة شريط الأسهم. الكلاس فيه خصائص `title` و`stockTimer` و`stock`، وقائمة `subscribers`، وبيقدّم عدة ميثودز:

- `subscribe()` - بيشترك في شريط الأسهم؛
- `unsubscribe()` - بيلغي الاشتراك من شريط الأسهم؛
- `notifySubscribers()` - بيبلّغ المشتركين بتغيّر السهم؛
- `setStock()` - بيضبط قيمة السهم؛
- `stopTicker()` - بيوقّف شريط الأسهم من إرسال أحداث السهم.

`GameStopStockTicker` و`GoogleStockTicker` و`TeslaStockTicker` كلاسات محددة لشريط الأسهم بترث من الكلاس الأساسي `StockTicker`.

كلاس `Stock` فيه خصائص `symbol` و`changeDirection` و`price` و`changeAmount` عشان يخزّن معلومات السهم.

`StockTickerSymbol` كلاس تعدادي بيعرّف رموز شريط الأسهم المدعومة - GME وGOOGL وTSLA.

`StockChangeDirection` كلاس تعدادي بيعرّف اتجاهات تغيّر السهم - صاعد وهابط.

`StockSubscriber` كلاس مجرّد بيُستخدم كأساس لكل الكلاسات المحددة بتاعة مشتركين الأسهم. الكلاس فيه خصائص `title` و`id` و`stockStreamController`، وgetter اسمه `stockStream`، وبيعرّف الميثود المجرّدة `update()` عشان تحدّث حالة المشترك.

`DefaultStockSubscriber` و`GrowingStockSubscriber` كلاسات محددة لمشتركين الأسهم بترث من الكلاس المجرّد `StockSubscriber`.

### StockTicker

كلاس أساسي بيطبّق الميثودز لكل الكلاسات المحددة بتاعة شريط الأسهم. خاصية `title` بتتستخدم في الواجهة لاختيار شريط الأسهم، و`stockTimer` بيطلع قيمة سهم جديدة بشكل دوريّ بتتخزّن في خاصية `stock` عن طريق الميثود `setStock()`. الكلاس كمان بيخزّن قائمة بمشتركين الأسهم اللي يقدروا يشتركوا في شريط الأسهم أو يلغوا الاشتراك باستخدام `subscribe()` و`unsubscribe()`. المشتركين بيتبلّغوا بتغيّر القيمة عن طريق استدعاء الميثود `notifySubscribers()`. وممكن توقّف مؤقّت السهم باستدعاء الميثود `stopTicker()`.

```dart
base class StockTicker {
  late final String title;
  late final Timer stockTimer;

  @protected
  Stock? stock;

  final _subscribers = <StockSubscriber>[];

  void subscribe(StockSubscriber subscriber) => _subscribers.add(subscriber);

  void unsubscribe(StockSubscriber subscriber) =>
      _subscribers.removeWhere((s) => s.id == subscriber.id);

  void notifySubscribers() {
    for (final subscriber in _subscribers) {
      subscriber.update(stock!);
    }
  }

  void setStock(StockTickerSymbol stockTickerSymbol, int min, int max) {
    final lastStock = stock;
    final price = faker.randomGenerator.integer(max, min: min) / 100;
    final changeAmount = lastStock != null ? price - lastStock.price : 0.0;

    stock = Stock(
      changeAmount: changeAmount.abs(),
      changeDirection: changeAmount > 0
          ? StockChangeDirection.growing
          : StockChangeDirection.falling,
      price: price,
      symbol: stockTickerSymbol,
    );
  }

  void stopTicker() => stockTimer.cancel();
}
```

### كلاسات شريط الأسهم المحددة

كل الكلاسات المحددة بتاعة شريط الأسهم بترث من الكلاس المجرّد `StockTicker`.

- `GameStopStockTicker` - شريط أسهم بتاع أسهم GameStop بيطلع حدث سهم جديد كل 2 ثانية.

```dart
final class GameStopStockTicker extends StockTicker {
  GameStopStockTicker() {
    title = StockTickerSymbol.GME.name;
    stockTimer = Timer.periodic(
      const Duration(seconds: 2),
      (_) {
        setStock(StockTickerSymbol.GME, 16000, 22000);
        notifySubscribers();
      },
    );
  }
}
```

- `TeslaStockTicker` - شريط أسهم بتاع أسهم Tesla بيطلع حدث سهم جديد كل 3 ثواني.

```dart
final class TeslaStockTicker extends StockTicker {
  TeslaStockTicker() {
    title = StockTickerSymbol.TSLA.name;
    stockTimer = Timer.periodic(
      const Duration(seconds: 3),
      (_) {
        setStock(StockTickerSymbol.TSLA, 60000, 65000);
        notifySubscribers();
      },
    );
  }
}
```

- `GoogleStockTicker` - شريط أسهم بتاع أسهم Google بيطلع حدث سهم جديد كل 5 ثواني.

```dart
final class GoogleStockTicker extends StockTicker {
  GoogleStockTicker() {
    title = StockTickerSymbol.GOOGL.name;
    stockTimer = Timer.periodic(
      const Duration(seconds: 5),
      (_) {
        setStock(StockTickerSymbol.GOOGL, 200000, 204000);
        notifySubscribers();
      },
    );
  }
}
```

### Stock

كلاس بسيط لتخزين معلومات السهم. كلاس `Stock` فيه بيانات رمز شريط الأسهم واتجاه تغيّر السهم والسعر الحالي ومقدار التغيّر.

```dart
class Stock {
  const Stock({
    required this.symbol,
    required this.changeDirection,
    required this.price,
    required this.changeAmount,
  });

  final StockTickerSymbol symbol;
  final StockChangeDirection changeDirection;
  final double price;
  final double changeAmount;
}
```

### StockTickerSymbol

نوع خاص من الكلاسات - `enumeration` - عشان يعرّف رموز شريط الأسهم المدعومة.

```dart
enum StockTickerSymbol {
  GME,
  GOOGL,
  TSLA,
}
```

### StockChangeDirection

نوع خاص من الكلاسات - `enumeration` - عشان يعرّف اتجاهات تغيّر السهم.

```dart
enum StockChangeDirection {
  falling,
  growing,
}
```

### StockSubscriber

كلاس مجرّد فيه الخصائص الأساسية لكل الكلاسات المحددة بتاعة شريط الأسهم. خاصية `title` بتتستخدم في الواجهة لاختيار مشترك الأسهم، و`id` بيميّز المشترك بشكل فريد. قيم الأسهم المحدّثة بتتضاف لـ`stockStreamController` وبتطلع عبر `stockStream`. الميثود المجرّدة `update()` معرّفة ولازم كل الكلاسات المحددة بتاعة مشتركين الأسهم تنفّذها.

```dart
abstract class StockSubscriber {
  late final String title;

  final id = faker.guid.guid();

  @protected
  final StreamController<Stock> stockStreamController =
      StreamController.broadcast();

  Stream<Stock> get stockStream => stockStreamController.stream;

  void update(Stock stock);
}
```

### كلاسات مشتركين الأسهم المحددة

- `DefaultStockSubscriber` - مشترك أسهم افتراضي بيطلع كل تغيّر في السهم لما يتحدّث.

```dart
class DefaultStockSubscriber extends StockSubscriber {
  DefaultStockSubscriber() {
    title = 'All stocks';
  }

  @override
  void update(Stock stock) {
    stockStreamController.add(stock);
  }
}
```

- `GrowingStockSubscriber` - مشترك أسهم بيطلع بس تغيّرات الأسهم الصاعدة لما يتحدّث.

```dart
class GrowingStockSubscriber extends StockSubscriber {
  GrowingStockSubscriber() {
    title = 'Growing stocks';
  }

  @override
  void update(Stock stock) {
    if (stock.changeDirection == StockChangeDirection.growing) {
      stockStreamController.add(stock);
    }
  }
}
```

### مثال

`ObserverExample` فيه قائمة من `StockSubscriber` وكمان قائمة من كائنات `StockTickerModel` (كلاس محدد لـ`StockTicker` مع علامة بتبيّن لو المستخدم مشترك في شريط الأسهم ولا لا).

تقدر تغيّر كلاس المشترك المحدد بسهولة باستخدام ويدجت `StockSubscriberSelection`. وكمان `StockTickerSelection` بيسمح لك تشترك أو تلغي الاشتراك في شريط أسهم معيّن أثناء التشغيل.

```dart
class ObserverExample extends StatefulWidget {
  const ObserverExample();

  @override
  _ObserverExampleState createState() => _ObserverExampleState();
}

class _ObserverExampleState extends State<ObserverExample> {
  final _stockSubscriberList = <StockSubscriber>[
    DefaultStockSubscriber(),
    GrowingStockSubscriber(),
  ];
  final _stockTickers = <StockTickerModel>[
    StockTickerModel(stockTicker: GameStopStockTicker()),
    StockTickerModel(stockTicker: GoogleStockTicker()),
    StockTickerModel(stockTicker: TeslaStockTicker()),
  ];
  final _stockEntries = <Stock>[];

  StreamSubscription<Stock>? _stockStreamSubscription;
  StockSubscriber _subscriber = DefaultStockSubscriber();
  var _selectedSubscriberIndex = 0;

  @override
  void initState() {
    super.initState();

    _stockStreamSubscription = _subscriber.stockStream.listen(_onStockChange);
  }

  @override
  void dispose() {
    for (final ticker in _stockTickers) {
      ticker.stockTicker.stopTicker();
    }

    _stockStreamSubscription?.cancel();

    super.dispose();
  }

  void _onStockChange(Stock stock) => setState(() => _stockEntries.add(stock));

  void _setSelectedSubscriberIndex(int? index) {
    for (final ticker in _stockTickers) {
      if (ticker.subscribed) {
        ticker.toggleSubscribed();
        ticker.stockTicker.unsubscribe(_subscriber);
      }
    }

    _stockStreamSubscription?.cancel();

    setState(() {
      _stockEntries.clear();
      _selectedSubscriberIndex = index!;
      _subscriber = _stockSubscriberList[_selectedSubscriberIndex];
      _stockStreamSubscription = _subscriber.stockStream.listen(_onStockChange);
    });
  }

  void _toggleStockTickerSelection(int index) {
    final stockTickerModel = _stockTickers[index];
    final stockTicker = stockTickerModel.stockTicker;

    if (stockTickerModel.subscribed) {
      stockTicker.unsubscribe(_subscriber);
    } else {
      stockTicker.subscribe(_subscriber);
    }

    setState(() => stockTickerModel.toggleSubscribed());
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
            StockSubscriberSelection(
              stockSubscriberList: _stockSubscriberList,
              selectedIndex: _selectedSubscriberIndex,
              onChanged: _setSelectedSubscriberIndex,
            ),
            StockTickerSelection(
              stockTickers: _stockTickers,
              onChanged: _toggleStockTickerSelection,
            ),
            Column(
              children: [
                for (final stock in _stockEntries.reversed)
                  StockRow(stock: stock),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
```
