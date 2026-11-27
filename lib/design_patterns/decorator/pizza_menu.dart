import 'pizza.dart';
import 'pizza_base.dart';
import 'pizza_topping_data.dart';
import 'pizza_toppings/pizza_toppings.dart';

class PizzaMenu {
  final Map<int, PizzaToppingData> _pizzaToppingsDataMap = {
    1: PizzaToppingData('ريحان'),
    2: PizzaToppingData('موزاريلا'),
    3: PizzaToppingData('زيت زيتون'),
    4: PizzaToppingData('أوريجانو'),
    5: PizzaToppingData('بيكورينو'),
    6: PizzaToppingData('ببروني'),
    7: PizzaToppingData('صوص'),
  };

  Map<int, PizzaToppingData> getPizzaToppingsDataMap() => _pizzaToppingsDataMap;

  Pizza getPizza(int index, Map<int, PizzaToppingData> pizzaToppingsDataMap) => switch (index) {
    0 => _getMargherita(),
    1 => _getPepperoni(),
    2 => _getCustom(pizzaToppingsDataMap),
    _ => throw Exception("Index of '$index' does not exist."),
  };

  Pizza _getMargherita() {
    Pizza pizza = const PizzaBase('بيتزا مارغريتا');
    pizza = Sauce(pizza);
    pizza = Mozzarella(pizza);
    pizza = Basil(pizza);
    pizza = Oregano(pizza);
    pizza = Pecorino(pizza);
    pizza = OliveOil(pizza);

    return pizza;
  }

  Pizza _getPepperoni() {
    Pizza pizza = const PizzaBase('بيتزا بيبروني');
    pizza = Sauce(pizza);
    pizza = Mozzarella(pizza);
    pizza = Pepperoni(pizza);
    pizza = Oregano(pizza);

    return pizza;
  }

  Pizza _getCustom(Map<int, PizzaToppingData> pizzaToppingsDataMap) {
    Pizza pizza = const PizzaBase('بيتزا مخصصة');

    if (pizzaToppingsDataMap[1]!.selected) pizza = Basil(pizza);
    if (pizzaToppingsDataMap[2]!.selected) pizza = Mozzarella(pizza);
    if (pizzaToppingsDataMap[3]!.selected) pizza = OliveOil(pizza);
    if (pizzaToppingsDataMap[4]!.selected) pizza = Oregano(pizza);
    if (pizzaToppingsDataMap[5]!.selected) pizza = Pecorino(pizza);
    if (pizzaToppingsDataMap[6]!.selected) pizza = Pepperoni(pizza);
    if (pizzaToppingsDataMap[7]!.selected) pizza = Sauce(pizza);

    return pizza;
  }
}
