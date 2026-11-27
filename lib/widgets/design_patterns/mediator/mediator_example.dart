import 'package:faker/faker.dart';
import 'package:flutter/material.dart';

import '../../../constants/constants.dart';
import '../../../design_patterns/mediator/mediator.dart';
import '../../../themes.dart';
import '../../platform_specific/platform_button.dart';
import 'notification_list.dart';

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

  void _sendToAll() => setState(() => _admin.send('أهلاً'));

  void _sendToQa() => setState(() => _admin.sendTo<Tester>('خطأ!'));

  void _sendToDevelopers() => setState(() => _admin.sendTo<Developer>('أهلاً بالعالم!'));

  void _addTeamMember() {
    final name = '${faker.person.firstName()} ${faker.person.lastName()}';
    final teamMember = faker.randomGenerator.boolean() ? Tester(name: name) : Developer(name: name);

    setState(() => _notificationHub.register(teamMember));
  }

  void _sendFromMember(TeamMember member) => setState(() => member.send('أهلاً من ${member.name}'));

  @override
  Widget build(BuildContext context) {
    return ScrollConfiguration(
      behavior: const ScrollBehavior(),
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: LayoutConstants.paddingL),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            PlatformButton(
              text: "الأدمن: ابعت 'أهلاً' للكل",
              materialColor: appPrimary,
              materialTextColor: Colors.white,
              onPressed: _sendToAll,
            ),
            PlatformButton(
              text: "الأدمن: ابعت 'خطأ!' لفريق الجودة",
              materialColor: appPrimary,
              materialTextColor: Colors.white,
              onPressed: _sendToQa,
            ),
            PlatformButton(
              text: "الأدمن: ابعت 'أهلاً بالعالم!' للمطورين",
              materialColor: appPrimary,
              materialTextColor: Colors.white,
              onPressed: _sendToDevelopers,
            ),
            const Divider(),
            PlatformButton(
              text: "ضيف عضو للفريق",
              materialColor: appPrimary,
              materialTextColor: Colors.white,
              onPressed: _addTeamMember,
            ),
            const SizedBox(height: LayoutConstants.spaceL),
            NotificationList(members: _notificationHub.getTeamMembers(), onTap: _sendFromMember),
          ],
        ),
      ),
    );
  }
}
