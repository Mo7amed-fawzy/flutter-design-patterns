import '../pizza_decorator.dart';

class Pepperoni extends PizzaDecorator {
  const Pepperoni(super.pizza);

  @override
  String getDescription() => '${pizza.getDescription()}\n- ببروني';

  @override
  double getPrice() => pizza.getPrice() + 1.5;
}
