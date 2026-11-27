import '../pizza_decorator.dart';

class Pecorino extends PizzaDecorator {
  const Pecorino(super.pizza);

  @override
  String getDescription() => '${pizza.getDescription()}\n- بيكورينو';

  @override
  double getPrice() => pizza.getPrice() + 0.7;
}
