import '../ishipping_costs_strategy.dart';
import '../order/order.dart';

class PriorityShippingStrategy implements IShippingCostsStrategy {
  @override
  String label = 'شحن بأولوية';

  @override
  double calculate(Order order) => 9.99;
}
