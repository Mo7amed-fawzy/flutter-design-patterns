import 'package:flutter/cupertino.dart';

import '../custom_dialog.dart';

class IosAlertDialog extends CustomDialog {
  const IosAlertDialog();

  @override
  String getTitle() => 'مربع حوار تنبيه iOS';

  @override
  Widget create(BuildContext context) {
    return CupertinoAlertDialog(
      title: Text(getTitle()),
      content: const Text('ده مربع حوار بطراز Cupertino!'),
      actions: <Widget>[CupertinoButton(onPressed: Navigator.of(context).pop, child: const Text('إغلاق'))],
    );
  }
}
