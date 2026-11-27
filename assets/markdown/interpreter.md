## مخطط الكلاس

![مخطط كلاس المفسّر](resource:assets/images/interpreter/interpreter.png)

## التنفيذ

### مخطط الكلاس

مخطط الكلاس اللي تحت بيوضّح تنفيذ نمط التصميم **المفسّر**.

![مخطط تنفيذ كلاس المفسّر](resource:assets/images/interpreter/interpreter_implementation.png)

`IExpression` بيعرّف واجهة مشتركة للتعابير الطرفية وغير الطرفية اللي بتنفّذ ميثود `interpret()`:

- `Number` - تعبير طرفي للأرقام؛
- `Multiply` - تعبير غير طرفي لعملية الضرب؛
- `Subtract` - تعبير غير طرفي لعملية الطرح؛
- `Add` - تعبير غير طرفي لعملية الجمع.

كل التعابير غير الطرفية فيها تعابير يسار ويمين من نوع `IExpression`، وبتتستخدم في ميثود `interpret()` عشان تحسب نتيجة العملية.

كلاس `ExpressionContext` فيه خطوات حل التعبير اللاحق (postfix)، وويدجت `ExpressionSection` بتستخدمه عشان تجيب الخطوات دي، والكلاسات اللي بتنفّذ واجهة `IExpression` بتستخدمه عشان تضيف خطوة حل معيّنة للسياق.

`ExpressionSection` بتستخدم كلاس `ExpressionHelpers` عشان تبني شجرة التعبير للتعبير اللاحق، وتستخدم `ExpressionContext` عشان تجيب خطوات حل التعبير اللاحق المحدد.

### IExpression

واجهة بتعرّف ميثود `interpret()` اللي لازم كلاسات التعابير الطرفية وغير الطرفية تنفّذها.

```
abstract interface class IExpression {
  int interpret(ExpressionContext context);
}
```

### ExpressionContext

كلاس بيعرّف السياق اللي بيخزّن خطوات حل التعبير اللاحق، والعميل والكلاسات اللي بتنفّذ واجهة `IExpression` بيستخدموه.

```dart
class ExpressionContext {
  final List<String> _solutionSteps = [];

  List<String> getSolutionSteps() => _solutionSteps;

  void addSolutionStep(String operatorSymbol, int left, int right, int result) {
    final solutionStep =
        '${_solutionSteps.length + 1}) $left $operatorSymbol $right = $result';

    _solutionSteps.add(solutionStep);
  }
}
```

### ExpressionHelpers

كلاس مساعد بيستخدمه العميل عشان يبني شجرة التعبير من إدخال التعبير اللاحق المُعطى.

```dart
class ExpressionHelpers {
  const ExpressionHelpers._();

  static final List<String> _operators = ['+', '-', '*'];

  static IExpression buildExpressionTree(String postfixExpression) {
    final expressionStack = ListQueue<IExpression>();

    for (final symbol in postfixExpression.split(' ')) {
      if (_isOperator(symbol)) {
        final rightExpression = expressionStack.removeLast();
        final leftExpression = expressionStack.removeLast();
        final nonterminalExpression =
            _getNonterminalExpression(symbol, leftExpression, rightExpression);

        expressionStack.addLast(nonterminalExpression);
      } else {
        final numberExpression = Number(int.parse(symbol));

        expressionStack.addLast(numberExpression);
      }
    }

    return expressionStack.single;
  }

  static bool _isOperator(String symbol) {
    return _operators.contains(symbol);
  }

  static IExpression _getNonterminalExpression(
    String symbol,
    IExpression leftExpression,
    IExpression rightExpression,
  ) =>
      switch (symbol) {
        '+' => Add(leftExpression, rightExpression),
        '-' => Subtract(leftExpression, rightExpression),
        '*' => Multiply(leftExpression, rightExpression),
        _ => throw Exception('Expression is not defined.'),
      };
}
```

### Number

كلاس تعبير طرفي بيعرّف الرقم في التعبير اللاحق.

```dart
class Number implements IExpression {
  const Number(this.number);

  final int number;

  @override
  int interpret(ExpressionContext context) => number;
}
```

### التعابير غير الطرفية

- `Add` - بيعرّف عملية الجمع وبيضيف خطوة حل الجمع لـ`ExpressionContext`. نتيجة العملية دي هي مجموع التعبيرين الأيسر والأيمن.

```dart
class Add implements IExpression {
  const Add(this.leftExpression, this.rightExpression);

  final IExpression leftExpression;
  final IExpression rightExpression;

  @override
  int interpret(ExpressionContext context) {
    final left = leftExpression.interpret(context);
    final right = rightExpression.interpret(context);
    final result = left + right;

    context.addSolutionStep('+', left, right, result);

    return result;
  }
}
```

- `Subtract` - بيعرّف عملية الطرح وبيضيف خطوة حل الطرح لـ`ExpressionContext`. النتيجة هي الفرق بين التعبيرين الأيسر والأيمن.

```dart
class Subtract implements IExpression {
  const Subtract(this.leftExpression, this.rightExpression);

  final IExpression leftExpression;
  final IExpression rightExpression;

  @override
  int interpret(ExpressionContext context) {
    final left = leftExpression.interpret(context);
    final right = rightExpression.interpret(context);
    final result = left - right;

    context.addSolutionStep('-', left, right, result);

    return result;
  }
}
```

- `Multiply` - بيعرّف عملية الضرب وبيضيف خطوة حل الضرب لـ`ExpressionContext`. النتيجة هي حاصل ضرب التعبيرين الأيسر والأيمن.

```dart
class Multiply implements IExpression {
  const Multiply(this.leftExpression, this.rightExpression);

  final IExpression leftExpression;
  final IExpression rightExpression;

  @override
  int interpret(ExpressionContext context) {
    final left = leftExpression.interpret(context);
    final right = rightExpression.interpret(context);
    final result = left * right;

    context.addSolutionStep('*', left, right, result);

    return result;
  }
}
```

### مثال

- ويدجت `InterpreterExample` فيه قائمة بالتعابير اللاحقة. لكل تعبير في القائمة `_postfixExpressions`، ويدجت `ExpressionSection` اتعمل وتمرّله نسخة التعبير اللاحق المحددة عن طريق الكونستراكتور.

```dart
class InterpreterExample extends StatefulWidget {
  const InterpreterExample();

  @override
  _InterpreterExampleState createState() => _InterpreterExampleState();
}

class _InterpreterExampleState extends State<InterpreterExample> {
  final List<String> _postfixExpressions = [
    '20 3 5 * - 2 3 * +',
    '1 1 1 1 1 + + + * 2 -',
    '123 12 1 - - 12 9 * -',
    '9 8 7 6 5 4 3 2 1 + - + - + - + -',
  ];

  @override
  Widget build(BuildContext context) {
    return ScrollConfiguration(
      behavior: const ScrollBehavior(),
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(
          horizontal: LayoutConstants.paddingL,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            for (final postfixExpression in _postfixExpressions)
              ExpressionSection(postfixExpression: postfixExpression),
          ],
        ),
      ),
    );
  }
}
```

- `ExpressionSection` بتستخدم `postfixExpression` المُعطى وتبني شجرة التعبير باستخدام كلاس `ExpressionHelpers` لما نضغط زر 'Solve'. ميثود `buildExpressionTree()` بترجّع تعبير غير طرفي واحد من نوع `IExpression`، وبتتستخدم عشان تحسب النتيجة النهائية للتعبير اللاحق المُعطى. الويدجت/الميثود نفسها مش مهمّها التنفيذ المحدد للتعبير غير الطرفي، بس بتستدعي ميثود `interpret()` على التعبير عشان تجيب النتيجة النهائية. كمان قائمة خطوات الحل عشان نوصل للنتيجة النهائية بتتجيب من `ExpressionContext` باستخدام ميثود `getSolutionSteps()` وتتعرض في الـ UI.

```dart
class ExpressionSection extends StatefulWidget {
  final String postfixExpression;

  const ExpressionSection({
    required this.postfixExpression,
  });

  @override
  _ExpressionSectionState createState() => _ExpressionSectionState();
}

class _ExpressionSectionState extends State<ExpressionSection> {
  final _expressionContext = ExpressionContext();
  final List<String> _solutionSteps = [];

  void _solvePrefixExpression() {
    final solutionSteps = <String>[];
    final expression =
        ExpressionHelpers.buildExpressionTree(widget.postfixExpression);
    final result = expression.interpret(_expressionContext);

    solutionSteps
      ..addAll(_expressionContext.getSolutionSteps())
      ..add('Result: $result');

    setState(() => _solutionSteps.addAll(solutionSteps));
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          widget.postfixExpression,
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: LayoutConstants.spaceM),
        AnimatedCrossFade(
          duration: const Duration(milliseconds: 250),
          firstChild: PlatformButton(
            materialColor: Colors.black,
            materialTextColor: Colors.white,
            onPressed: _solvePrefixExpression,
            text: 'Solve',
          ),
          secondChild: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              for (final solutionStep in _solutionSteps)
                Text(
                  solutionStep,
                  style: Theme.of(context).textTheme.titleSmall,
                ),
            ],
          ),
          crossFadeState: _solutionSteps.isEmpty
              ? CrossFadeState.showFirst
              : CrossFadeState.showSecond,
        ),
        const SizedBox(height: LayoutConstants.spaceXL),
      ],
    );
  }
}
```
