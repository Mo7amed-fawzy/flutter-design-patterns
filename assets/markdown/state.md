## مخطط الكلاس

![مخطط كلاس الحالة](resource:assets/images/state/state.png)

## التنفيذ

### مخطط الكلاس

مخطط الكلاس اللي تحت بيوضّح تنفيذ نمط **الحالة**.

![مخطط تنفيذ نمط الحالة](resource:assets/images/state/state_implementation.png)

`IState` بيعرّف واجهة مشتركة لكل الحالات المحددة:

- `nextState()` - بيغيّر الحالة الحالية في كائن `StateContext` للحالة اللي بعدها؛
- `render()` - بيرسم واجهة حالة محددة.

`NoResultsState` و`ErrorState` و`LoadingState` و`LoadedState` تنفيذات محددة للواجهة `IState`. كل حالة بتعرّف مكوّن الواجهة بتاعها عبر الميثود `render()`، وكمان بتستخدم حالة (أو حالات، لو الحالة الجاية بتتختار من أكتر من خيار حسب السياق) من نوع `IState` في `nextState()`، واللي بتتغيّر باستدعاء الميثود `nextState()`. وغير كده، `LoadedState` فيها قائمة أسماء بتيجي عبر كونستركتور الحالة، و`LoadingState` بتستخدم `FakeApi` عشان تجيب قائمة أسماء متولّدة عشوائيًا.

`StateContext` بيحفظ الحالة الحالية من نوع `IState` في الخاصية الخاصة `currentState`، وبيعرّف عدة ميثودز:

- `setState()` - بيغيّر الحالة الحالية؛
- `nextState()` - بيطلق الميثود `nextState()` على الحالة الحالية؛
- `dispose()` - بيقفل الـstream بتاع `stateStream` بأمان.

الحالة الحالية بتتعرَض للواجهة باستخدام الـstream `outState`.

ويدجت `StateExample` فيه كائن `StateContext` عشان يتتبّع تغيّرات الحالة ويطلّقها، وكمان بيستخدم `NoResultsState` كحالة ابتدائية للمثال.

### IState

واجهة بعرّف ميثودز لازم كل كلاسات الحالة المحددة تنفّذها.

```dart
abstract interface class IState {
  Future<void> nextState(StateContext context);
  Widget render();
}
```

### StateContext

كلاس بيحتوي الحالة الحالية في الخاصية `currentState` وبيعرَضها للواجهة عبر الـstream `outState`. وسياق الحالة كمان بيعرّف الميثود `nextState()` اللي الواجهة بتستخدمها عشان تطلّق تغيير الحالة. والحالة نفسها بتتغيّر/تتضبط عبر الميثود `setState()` بإنك تمرّر الحالة الجاية من نوع `IState` كبارامتر.

```dart
class StateContext {
  final _stateStream = StreamController<IState>();
  Sink<IState> get _inState => _stateStream.sink;
  Stream<IState> get outState => _stateStream.stream;

  late IState _currentState;

  StateContext() {
    _currentState = const NoResultsState();
    _addCurrentStateToStream();
  }

  void dispose() {
    _stateStream.close();
  }

  void setState(IState state) {
    _currentState = state;
    _addCurrentStateToStream();
  }

  void _addCurrentStateToStream() {
    _inState.add(_currentState);
  }

  Future<void> nextState() async {
    await _currentState.nextState(this);

    if (_currentState is LoadingState) {
      await _currentState.nextState(this);
    }
  }
}
```

### تنفيذات محددة للواجهة `IState`

- `ErrorState` - بينفّذ الحالة المحددة اللي بتتستخدم لما يحصل خطأ غير متوقع في الـAPI ولازم يتعرض ويدجت الخطأ.

```dart
class ErrorState implements IState {
  const ErrorState();

  @override
  Future<void> nextState(StateContext context) async {
    context.setState(const LoadingState());
  }

  @override
  Widget render() {
    return const Text(
      'Oops! Something went wrong...',
      style: TextStyle(
        color: Colors.red,
        fontSize: 24.0,
      ),
      textAlign: TextAlign.center,
    );
  }
}
```

- `LoadedState` - بينفّذ الحالة المحددة اللي بتتستخدم لما الموارد تتحمّل من الـAPI من غير أخطاء ولازم يتعرض ويدجت النتيجة على الشاشة.

```dart
class LoadedState implements IState {
  const LoadedState(this.names);

  final List<String> names;

  @override
  Future<void> nextState(StateContext context) async {
    context.setState(const LoadingState());
  }

  @override
  Widget render() {
    return Column(
      children: names
          .map(
            (name) => Card(
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: Colors.grey,
                  foregroundColor: Colors.white,
                  child: Text(name[0]),
                ),
                title: Text(name),
              ),
            ),
          )
          .toList(),
    );
  }
}
```

- `NoResultsState` - بينفّذ الحالة المحددة اللي بتتستخدم لما قائمة الموارد تتحمّل من الـAPI من غير خطأ، بس القائمة فاضية. وكمان الحالة دي بتتستخدم في البداية في ويدجت `StateExample`.

```dart
class NoResultsState implements IState {
  const NoResultsState();

  @override
  Future<void> nextState(StateContext context) async {
    context.setState(const LoadingState());
  }

  @override
  Widget render() {
    return const Text(
      'No Results',
      style: TextStyle(fontSize: 24.0),
      textAlign: TextAlign.center,
    );
  }
}
```

- `LoadingState` - بينفّذ الحالة المحددة اللي بتتستخدم أثناء تحميل الموارد من `FakeApi`. وكمان الحالة اللي بعدها بتتضبط في الميثود `nextState()` بناءً على نتيجة التحميل.

```dart
class LoadingState implements IState {
  const LoadingState({
    this.api = const FakeApi(),
  });

  final FakeApi api;

  @override
  Future<void> nextState(StateContext context) async {
    try {
      final resultList = await api.getNames();

      context.setState(
        resultList.isEmpty ? const NoResultsState() : LoadedState(resultList),
      );
    } on Exception {
      context.setState(const ErrorState());
    }
  }

  @override
  Widget render() {
    return const CircularProgressIndicator(
      backgroundColor: Colors.transparent,
      valueColor: AlwaysStoppedAnimation<Color>(
        Colors.black,
      ),
    );
  }
}
```

### FakeApi

API وهمي بيُستخدم لتوليد قائمة أسماء أشخاص عشوائيًا. الميثود `getNames()` ممكن ترجّع قائمة أسماء أو ترمي استثناء (خطأ) عشوائيًا. كمان الميثود `getRandomNames()` بترجّع عشوائيًا قائمة أسماء أو قائمة فاضية. السلوك ده اتنفّذ لأغراض العرض عشان يوري كل الحالات الممكنة والمختلفة في الواجهة.

```dart
class FakeApi {
  const FakeApi();

  Future<List<String>> getNames() => Future.delayed(
        const Duration(seconds: 2),
        () {
          if (random.boolean()) return _getRandomNames();

          throw Exception('Unexpected error');
        },
      );

  List<String> _getRandomNames() => List.generate(
        random.boolean() ? 3 : 0,
        (_) => faker.person.name(),
      );
}
```

### مثال

ويدجت `StateExample` فيه `StateContext`، وبيشترك في الـstream بتاع الحالة الحالية `outState` وبيقدّم ويدجت الواجهة المناسب بتنفيذ الميثود `render()` بتاعة الحالة. الحالة الحالية ممكن تتغيّر بتحفيز الميثود `changeState()` (بضغط زرار `Load names` في الواجهة). ويدجت `StateExample` بيعرف بس كلاس الحالة الابتدائية - `NoResultsState` - ومش عارف أي تفاصيل عن الحالات التانية المحتملة، لأن التعامل معاها متعرّف في كلاس `StateContext`. وده بيسمح بفصل منطق الأعمال عن كود العرض، وإضافة حالات جديدة من نوع `IState` للتطبيق من غير أي تغييرات في مكوّنات الواجهة.

```dart
class StateExample extends StatefulWidget {
  const StateExample();

  @override
  _StateExampleState createState() => _StateExampleState();
}

class _StateExampleState extends State<StateExample> {
  final _stateContext = StateContext();

  Future<void> _changeState() async {
    await _stateContext.nextState();
  }

  @override
  void dispose() {
    _stateContext.dispose();
    super.dispose();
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
            PlatformButton(
              materialColor: Colors.black,
              materialTextColor: Colors.white,
              onPressed: _changeState,
              text: 'Load names',
            ),
            const SizedBox(height: LayoutConstants.spaceL),
            StreamBuilder<IState>(
              initialData: const NoResultsState(),
              stream: _stateContext.outState,
              builder: (context, snapshot) => snapshot.data!.render(),
            ),
          ],
        ),
      ),
    );
  }
}
```
