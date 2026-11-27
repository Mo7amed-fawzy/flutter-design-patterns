import '../pizza_decorator.dart';

class OliveOil extends PizzaDecorator {
  const OliveOil(super.pizza);

  @override
  String getDescription() => '${pizza.getDescription()}\n- زيت زيتون';

  @override
  double getPrice() => pizza.getPrice() + 0.1;
}
