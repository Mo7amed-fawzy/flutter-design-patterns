import 'example_state_base.dart';

final class ExampleStateWithoutSingleton extends ExampleStateBase {
  ExampleStateWithoutSingleton() {
    initialText = "اتعملت نسخة جديدة من 'ExampleStateWithoutSingleton'.";
    stateText = initialText;
  }
}
