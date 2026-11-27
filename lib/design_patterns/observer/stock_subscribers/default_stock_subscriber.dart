import '../stock.dart';
import '../stock_subscriber.dart';

class DefaultStockSubscriber extends StockSubscriber {
  DefaultStockSubscriber() {
    title = 'كل الأسهم';
  }

  @override
  void update(Stock stock) {
    stockStreamController.add(stock);
  }
}
