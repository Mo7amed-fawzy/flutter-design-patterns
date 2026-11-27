## مخطط الكلاس

![مخطط كلاس نمط سلسلة المسؤولية](resource:assets/images/chain_of_responsibility/chain_of_responsibility.png)

## التنفيذ

### مخطط الكلاس

مخطط الكلاس اللي تحت بيوضّح إزاي اتطبّق نمط **سلسلة المسؤولية**:

![مخطط كلاس تنفيذ سلسلة المسؤولية](resource:assets/images/chain_of_responsibility/chain_of_responsibility_implementation.png)

`LogLevel` كلاس تعدادي بيعرّف مستويات السجل الممكنة: Debug وInfo وError.

كلاس `LogMessage` بيخزّن معلومات رسالة السجل: مستوى السجل ونص الرسالة. وكمان بيوفّر دالة عامة `getFormattedMessage()` عشان يهيّئ السجل ككائن ويدجت (بيستخدموا فيها دالة مساعدة خاصة `getLogEntryColor()` و getter اسمه `logLevelString`).

`LoggerBase` كلاس مجرّد بنستخدمه كأساس لكل المسجّلين المحددين:

- `logMessage()` - بيسجّل الرسالة بدالة `log()` وبيمرّر الطلب للسلسلة;
- `logDebug()` - بيسجّل الرسالة بمستوى Debug;
- `logInfo()` - بيسجّل الرسالة بمستوى Info;
- `logError()` - بيسجّل الرسالة بمستوى Error;
- `log()` - دالة مجرّدة لتسجيل الرسالة (لازم كل مسجّل محدد ينفّذها).

وكمان `LoggerBase` فيه إشارة للمسجّل اللي بعده (`nextLogger`) ومستوى السجل بتاعه (`logLevel`).

`DebugLogger` و`InfoLogger` و`ErrorLogger` هم مسجّلون ملموسون بيمدّدوا `LoggerBase` وينفّذوا دالة `log()` المجرّدة. `InfoLogger` بيستخدم `ExternalLoggingService` عشان يسجّل الرسائل، و`ErrorLogger` بيستخدم `MailService`.

كل المسجّلين المحددين بيستخدموا أو بيحقنوا كلاس `LogBloc` عشان يقلّدوا التسجيل الحقيقي ويقدّموا السجلات للواجهة.

`LogBloc` بيخزّن ليستة سجلات وبيعرّضها عبر الـ stream `outLogStream`. وكمان بيعرّف دالة `log()` عشان تضيف سجل جديد لليستة وتبلّغ مشتركين `outLogStream` بالليستة المحدّثة.

`ChainOfResponsibilityExample` بينشئ سلسلة مسجّلين ويستخدم الدوال العامة في `LoggerBase` عشان يسجّل الرسائل. وكمان بيهيّئ ويحتوي على نسخة `LogBloc` لتخزين السجلات وعرضها بعدين في الواجهة.

### LogLevel

نوع خاص من الكلاسات — `enumeration` — لتعريف مستويات السجل المختلفة. وكمان المعامل `<=` اتعاد تعريفه عشان يقارن لو مستوى سجل أقل أو يساوي التاني.

```dart
enum LogLevel {
  debug,
  info,
  error;

  bool operator <=(LogLevel logLevel) => index <= logLevel.index;
}
```

### LogMessage

كلاس بسيط لتخزين معلومات السجل: مستوى السجل والرسالة. الكلاس كمان بيعرّف getter خاص `logLevelString` لرجوع تمثيل نصي لمستوى سجل معيّن، ودالة خاصة `getLogEntryColor()` لرجوع لون السجل حسب مستواه. دالة `getFormattedMessage()` بترجّع السجل بصيغة منظّمة كويدجت `Text` بيُستخدم في الواجهة.

```dart
class LogMessage {
  const LogMessage({
    required this.logLevel,
    required this.message,
  });

  final LogLevel logLevel;
  final String message;

  String get _logLevelString =>
      logLevel.toString().split('.').last.toUpperCase();

  Color _getLogEntryColor() => switch (logLevel) {
        LogLevel.debug => Colors.grey,
        LogLevel.info => Colors.blue,
        LogLevel.error => Colors.red,
      };

  Widget getFormattedMessage() => Text(
        '$_logLevelString: $message',
        style: TextStyle(color: _getLogEntryColor()),
        textAlign: TextAlign.justify,
        overflow: TextOverflow.ellipsis,
        maxLines: 2,
      );
}
```

### LogBloc

كلاس مكوّن منطق عمل (BLoC) لتخزين رسائل السجل وتقديمها للواجهة عبر stream عام. السجلات الجديدة بتتضاف لليستة بدالة `log()`، وكل السجلات تتقرأ من `outLogStream`.

```dart
class LogBloc {
  final List<LogMessage> _logs = [];
  final _logStream = StreamController<List<LogMessage>>();

  StreamSink<List<LogMessage>> get _inLogStream => _logStream.sink;
  Stream<List<LogMessage>> get outLogStream => _logStream.stream;

  void log(LogMessage logMessage) {
    _logs.add(logMessage);
    _inLogStream.add(UnmodifiableListView(_logs));
  }

  void dispose() {
    _logStream.close();
  }
}
```

### ExternalLoggingService

كلاس بسيط بيمثّل خدمة تسجيل خارجية حقيقية. بدل ما يبعت رسالة السجل لخدمة طرف تالت (اللي فعليًا ممكن تتندى في دالة `logMessage()`)، بيكتفي بعرض الرسالة في الواجهة عبر `LogBloc`.

```dart
class ExternalLoggingService {
  const ExternalLoggingService(this.logBloc);

  final LogBloc logBloc;

  void logMessage(LogLevel logLevel, String message) {
    final logMessage = LogMessage(logLevel: logLevel, message: message);

    // Send log message to the external logging service

    // Log message
    logBloc.log(logMessage);
  }
}
```

### MailService

كلاس بسيط بيمثّل خدمة تسجيل بريد حقيقية. بدل ما يبعت رسالة السجل كإيميل للمستخدم، بيكتفي بعرض الرسالة في الواجهة عبر `LogBloc`.

```dart
class MailService {
  const MailService(this.logBloc);

  final LogBloc logBloc;

  void sendErrorMail(LogLevel logLevel, String message) {
    final logMessage = LogMessage(logLevel: logLevel, message: message);

    // Send error mail

    // Log message
    logBloc.log(logMessage);
  }
}
```

### LoggerBase

كلاس مجرّد للتنفيذ الأساسي للمسجّل. بيخزّن مستوى السجل وإشارة (خليفة) للمسجّل اللي بعده في السلسلة. والكلاس كمان بينفّذ دالة مشتركة `logMessage()` اللي بتسجّل الرسالة لو مستواها أقل من مستوى المسجّل الحالي، وبعدين بتمرّرها للخليفة (لو فيه). دالة `log()` المجرّدة لازم المسجّلين المحددين اللي بيمدّدوا `LoggerBase` ينفّذوها.

```dart
abstract class LoggerBase {
  const LoggerBase({
    required this.logLevel,
    LoggerBase? nextLogger,
  }) : _nextLogger = nextLogger;

  @protected
  final LogLevel logLevel;
  final LoggerBase? _nextLogger;

  void logMessage(LogLevel level, String message) {
    if (logLevel <= level) log(message);

    _nextLogger?.logMessage(level, message);
  }

  void logDebug(String message) => logMessage(LogLevel.debug, message);
  void logInfo(String message) => logMessage(LogLevel.info, message);
  void logError(String message) => logMessage(LogLevel.error, message);

  void log(String message);
}
```

### المسجّلون الملموسون

- `DebugLogger` - تنفيذ محدد للمسجّل بيضبط مستوى السجل على `Debug` وبيكتفي بعرض الرسالة في الواجهة عبر `LogBloc`.

```dart
class DebugLogger extends LoggerBase {
  const DebugLogger(
    this.logBloc, {
    super.nextLogger,
  }) : super(logLevel: LogLevel.debug);

  final LogBloc logBloc;

  @override
  void log(String message) {
    final logMessage = LogMessage(logLevel: logLevel, message: message);

    logBloc.log(logMessage);
  }
}
```

- `InfoLogger` - تنفيذ محدد للمسجّل بيضبط مستوى السجل على `Info` وبيستخدم `ExternalLoggingService` عشان يسجّل الرسالة.

```dart
class InfoLogger extends LoggerBase {
  InfoLogger(
    LogBloc logBloc, {
    super.nextLogger,
  })  : externalLoggingService = ExternalLoggingService(logBloc),
        super(logLevel: LogLevel.info);

  final ExternalLoggingService externalLoggingService;

  @override
  void log(String message) {
    externalLoggingService.logMessage(logLevel, message);
  }
}
```

- `ErrorLogger` - تنفيذ محدد للمسجّل بيضبط مستوى السجل على `Error` وبيستخدم `MailService` عشان يسجّل الرسالة.

```dart
class ErrorLogger extends LoggerBase {
  ErrorLogger(
    LogBloc logBloc, {
    super.nextLogger,
  })  : mailService = MailService(logBloc),
        super(logLevel: LogLevel.error);

  final MailService mailService;

  @override
  void log(String message) {
    mailService.sendErrorMail(logLevel, message);
  }
}
```

### المثال

ويدجت `ChainOfResponsibilityExample` بيهيّئ ويحتوي على كائن سلسلة المسجّلين (شوف دالة `initState()`). وكمان — عشان العرض — كائن `LogBloc` اتهيّأ هناك وبيُستخدم لإرسال السجلات وجلب ليستة منهم عبر الـ stream `outLogStream`.

بإنشا سلسلة مسجّلين، العميل — ويدجت `ChainOfResponsibilityExample` — مش مهتم بتفاصيل مين المسجّل اللي هيتعامل مع السجل، بيكتفي إنه يمرّر (يسجّل) الرسالة لسلسلة المسجّلين. بالطريقة دي المرسِل (العميل) والمستقبِل (المسجّل) منفصلين عن بعض، والسلسلة نفسها تتبنى وقت التشغيل بأي ترتيب أو شكل — مثلاً تقدر تتخطى مسجّل Debug في البيئات غير المحلية وتستخدم بس Info -> Error.

```dart
class ChainOfResponsibilityExample extends StatefulWidget {
  const ChainOfResponsibilityExample();

  @override
  _ChainOfResponsibilityExampleState createState() =>
      _ChainOfResponsibilityExampleState();
}

class _ChainOfResponsibilityExampleState
    extends State<ChainOfResponsibilityExample> {
  final logBloc = LogBloc();

  late final LoggerBase logger;

  @override
  void initState() {
    super.initState();

    logger = DebugLogger(
      logBloc,
      nextLogger: InfoLogger(
        logBloc,
        nextLogger: ErrorLogger(logBloc),
      ),
    );
  }

  @override
  void dispose() {
    logBloc.dispose();
    super.dispose();
  }

  String get randomLog => faker.lorem.sentence();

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
              onPressed: () => logger.logDebug(randomLog),
              text: 'Log debug',
            ),
            PlatformButton(
              materialColor: Colors.black,
              materialTextColor: Colors.white,
              onPressed: () => logger.logInfo(randomLog),
              text: 'Log info',
            ),
            PlatformButton(
              materialColor: Colors.black,
              materialTextColor: Colors.white,
              onPressed: () => logger.logError(randomLog),
              text: 'Log error',
            ),
            const Divider(),
            Row(
              children: <Widget>[
                Expanded(
                  child: StreamBuilder<List<LogMessage>>(
                    initialData: const [],
                    stream: logBloc.outLogStream,
                    builder: (context, snapshot) =>
                        LogMessagesColumn(logMessages: snapshot.data!),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
```
