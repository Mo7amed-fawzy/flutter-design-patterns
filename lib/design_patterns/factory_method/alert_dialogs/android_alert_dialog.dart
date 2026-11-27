import 'package:flutter/material.dart';

import '../custom_dialog.dart';

class AndroidAlertDialog extends CustomDialog {
  const AndroidAlertDialog();

  @override
  String getTitle() => 'مربع حوار تنبيه Android';

  @override
  Widget create(BuildContext context) {
    return AlertDialog(
      title: Text(getTitle()),
      content: const Text('ده مربع حوار بطراز Material!'),
      actions: <Widget>[TextButton(onPressed: Navigator.of(context).pop, child: const Text('إغلاق'))],
    );
  }
}
