import '../pizza_decorator.dart';

class Basil extends PizzaDecorator {
  const Basil(super.pizza);

  @override
  String getDescription() => '${pizza.getDescription()}\n- ريحان';

  @override
  double getPrice() => pizza.getPrice() + 0.2;
}
