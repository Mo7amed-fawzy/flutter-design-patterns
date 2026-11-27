## مخطط الكلاس

![مخطط كلاس الوسيط](resource:assets/images/mediator/mediator.png)

## التنفيذ

### مخطط الكلاس

مخطط الكلاس اللي تحت بيوضّح تنفيذ نمط التصميم **الوسيط**:

![مخطط تنفيذ كلاس الوسيط](resource:assets/images/mediator/mediator_implementation.png)

`TeamMember` كلاس أساسي بتستخدمه كل كلاسات أعضاء الفريق المحددة. الكلاس فيه خاصيّات `name` و`lastNotification` و`notificationHub`، وبيوفّر كذا ميثود:

- `receive()` - بيتلقّى الإشعار من مركز الإشعارات؛
- `send()` - بيبعّت إشعار؛
- `sendTo<T>()` - بيبعّت إشعار لأعضاء فريق محددين.

`Admin` و`Developer` و`Tester` كلاسات أعضاء فريق ملموسة بترث من الكلاس المجرّد `TeamMember` وكمان بيعملوا override للميثود الافتراضي `toString()`.

`NotificationHub` بيعرّف واجهة لكل مراكز الإشعارات المحددة:

- `getTeamMembers()` - بيرجّع قائمة بأعضاء الفريق في المركز؛
- `register()` - بيسجّل عضو فريق في المركز؛
- `send()` - بيبعّت إشعار للأعضاء المسجّلين؛
- `sendTo<T>()` - بيبعّت إشعار لأعضاء مسجّلين محددين.

`TeamNotificationHub` مركز إشعارات ملموس بينفّذ واجهة `NotificationHub`. وكمان الكلاس ده فيه قائمة بالأعضاء المسجّلين - `teamMembers`.

`MediatorExample` بيهيّئ ويحتوي على خاصية مركز إشعارات عشان يبعّت ويستقبل الإشعارات ويسجّل أعضاء الفريق في المركز.

### TeamMember

كلاس أساسي بينفّذ دوالات لكل كلاسات أعضاء الفريق المحددة. ميثود `receive()` بتحط قيمة `lastNotification`، وميثودي `send()` و`sendTo<T>()` بيبعّتوا إشعار باستخدام ميثودات `notificationHub` المناسبة.

```dart
base class TeamMember {
  TeamMember({
    required this.name,
  });

  final String name;

  NotificationHub? notificationHub;
  String? lastNotification;

  void receive(String from, String message) {
    lastNotification = '$from: "$message"';
  }

  void send(String message) {
    notificationHub?.send(this, message);
  }

  void sendTo<T extends TeamMember>(String message) {
    notificationHub?.sendTo<T>(this, message);
  }
}
```

### كلاسات أعضاء الفريق الملموسة

كل كلاسات أعضاء الفريق المحددة بترث من `TeamMember` وبتعمل override للميثود الافتراضي `toString()`.

- `Admin` - كلاس عضو فريق بيمثّل دور المدير.

```dart
final class Admin extends TeamMember {
  Admin({
    required super.name,
  });

  @override
  String toString() => '$name (Admin)';
}
```

- `Developer` - كلاس عضو فريق بيمثّل دور المطوّر.

```dart
final class Developer extends TeamMember {
  Developer({
    required super.name,
  });

  @override
  String toString() => '$name (Developer)';
}
```

- `Tester` - كلاس عضو فريق بيمثّل دور المختبر (QA).

```dart
final class Tester extends TeamMember {
  Tester({
    required super.name,
  });

  @override
  String toString() => '$name (QA)';
}
```

### NotificationHub

كلاس واجهة مجرّد بيعرّف دوالات لازم كلاسات مراكز الإشعارات المحددة تنفّذها. ميثود `getTeamMembers()` بترجّع قائمة بالأعضاء المسجّلين في المركز، و`register()` بيسجّل عضو جديد فيه. ميثود `send()` بتبعّت الإشعار لكل الأعضاء المسجّلين في المركز (ما عدا اللي بعت)، أما `sendTo<T>()` فبتبعّت الإشعار لأعضاء من نوع معيّن (ما عدا اللي بعت).

```dart
abstract interface class NotificationHub {
  List<TeamMember> getTeamMembers();
  void register(TeamMember member);
  void send(TeamMember sender, String message);
  void sendTo<T extends TeamMember>(TeamMember sender, String message);
}
```

### TeamNotificationHub

مركز إشعارات محدد بينفّذ واجهة `NotificationHub`. الكلاس كمان فيه خاصية خاصة `teamMembers` - قائمة بالأعضاء المسجّلين في المركز.

```dart
class TeamNotificationHub implements NotificationHub {
  TeamNotificationHub({
    List<TeamMember>? members,
  }) {
    members?.forEach(register);
  }

  final _teamMembers = <TeamMember>[];

  @override
  List<TeamMember> getTeamMembers() => _teamMembers;

  @override
  void register(TeamMember member) {
    member.notificationHub = this;

    _teamMembers.add(member);
  }

  @override
  void send(TeamMember sender, String message) {
    final filteredMembers = _teamMembers.where((m) => m != sender);

    for (final member in filteredMembers) {
      member.receive(sender.toString(), message);
    }
  }

  @override
  void sendTo<T extends TeamMember>(TeamMember sender, String message) {
    final filteredMembers =
        _teamMembers.where((m) => m != sender).whereType<T>();

    for (final member in filteredMembers) {
      member.receive(sender.toString(), message);
    }
  }
}
```

### مثال

ويدجت `MediatorExample` بيهيّئ `TeamNotificationHub` وبعدين بيستخدمه عشان يبعّت الإشعارات بين أعضاء الفريق.

أعضاء الفريق المحددين ما عندهم أي إشارة لبعضهم، وهم منفصلين تماماً. عشان يتواصلوا، بيستخدموا مركز الإشعارات اللي بيتولّى كل المنطق المطلوب لإرسال واستقبال إشعارات الفريق.

```dart
class MediatorExample extends StatefulWidget {
  const MediatorExample();

  @override
  _MediatorExampleState createState() => _MediatorExampleState();
}

class _MediatorExampleState extends State<MediatorExample> {
  late final NotificationHub _notificationHub;
  final _admin = Admin(name: 'God');

  @override
  void initState() {
    super.initState();

    final members = [
      _admin,
      Developer(name: 'Sea Sharp'),
      Developer(name: 'Jan Assembler'),
      Developer(name: 'Dove Dart'),
      Tester(name: 'Cori Debugger'),
      Tester(name: 'Tania Mocha'),
    ];
    _notificationHub = TeamNotificationHub(members: members);
  }

  void _sendToAll() => setState(() => _admin.send('Hello'));

  void _sendToQa() => setState(() => _admin.sendTo<Tester>('BUG!'));

  void _sendToDevelopers() => setState(
        () => _admin.sendTo<Developer>('Hello, World!'),
      );

  void _addTeamMember() {
    final name = '${faker.person.firstName()} ${faker.person.lastName()}';
    final teamMember = faker.randomGenerator.boolean()
        ? Tester(name: name)
        : Developer(name: name);

    setState(() => _notificationHub.register(teamMember));
  }

  void _sendFromMember(TeamMember member) => setState(
        () => member.send('Hello from ${member.name}'),
      );

  @override
  Widget build(BuildContext context) {
    return ScrollConfiguration(
      behavior: const ScrollBehavior(),
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(
          horizontal: LayoutConstants.paddingL,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            PlatformButton(
              text: "Admin: Send 'Hello' to all",
              materialColor: Colors.black,
              materialTextColor: Colors.white,
              onPressed: _sendToAll,
            ),
            PlatformButton(
              text: "Admin: Send 'BUG!' to QA",
              materialColor: Colors.black,
              materialTextColor: Colors.white,
              onPressed: _sendToQa,
            ),
            PlatformButton(
              text: "Admin: Send 'Hello, World!' to Developers",
              materialColor: Colors.black,
              materialTextColor: Colors.white,
              onPressed: _sendToDevelopers,
            ),
            const Divider(),
            PlatformButton(
              text: "Add team member",
              materialColor: Colors.black,
              materialTextColor: Colors.white,
              onPressed: _addTeamMember,
            ),
            const SizedBox(height: LayoutConstants.spaceL),
            NotificationList(
              members: _notificationHub.getTeamMembers(),
              onTap: _sendFromMember,
            ),
          ],
        ),
      ),
    );
  }
}
```
