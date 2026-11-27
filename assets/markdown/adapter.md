## مخطط الكلاس

![مخطط كلاس نمط المحوّل](resource:assets/images/adapter/adapter.png)

## التنفيذ

### مخطط الكلاس

مخطط الكلاس اللي تحت بيوضّح إزاي اتطبّق نمط المحوّل باستخدام طريقة **محوّل الكائن** (object adapter).

![مخطط كلاس تنفيذ المحوّل](resource:assets/images/adapter/adapter_implementation.png)

أول حاجة، في اتنين API: `JsonContactsApi` و`XmlContactsApi`. الاتنين بيرجّعوا معلومات جهات الاتصال بصيغتين مختلفتين — JSON وXML. علشان كده محتاجين محوّلين مختلفين يحوّلوا تمثيل جهات الاتصال إلى الصيغة المطلوبة في مكوّن `ContactsSection` (الويدجت) — ليستة من كائنات `Contact`. وعلشان نوحّد الاتفاق (الواجهة) بتاع المحوّلين، اتعملت كلاس مجرّد واجهة اسمها `IContactsAdapter` بتطلب من كل تنفيذاتها إنها تنفّذ دالة `getContacts()`. `JsonContactsAdapter` بينفّذ `IContactsAdapter`، بيستخدم `JsonContactsApi` عشان يجيب معلومات جهات الاتصال كنص JSON، وبعدين بيحلّها لليستة كائنات `Contact` وبيرجّعها عبر دالة `getContacts()`. ونفس الفكرة بالظبط في `XmlContactsAdapter`، بس بياناته من `XmlContactsApi` بصيغة XML.

### Contact

كلاس بسيط لتخزين معلومات جهة الاتصال.

```dart
class Contact {
  final String fullName;
  final String email;
  final bool favourite;

  const Contact({
    required this.fullName,
    required this.email,
    required this.favourite,
  });
}
```

### JsonContactsApi

API وهمي بيرجّع معلومات جهات الاتصال كنص JSON.

```dart
class JsonContactsApi {
  static const _contactsJson = '''
  {
    "contacts": [
      {
        "fullName": "John Doe (JSON)",
        "email": "johndoe@json.com",
        "favourite": true
      },
      {
        "fullName": "Emma Doe (JSON)",
        "email": "emmadoe@json.com",
        "favourite": false
      },
      {
        "fullName": "Michael Roe (JSON)",
        "email": "michaelroe@json.com",
        "favourite": false
      }
    ]
  }
  ''';

  const JsonContactsApi();

  String getContactsJson() => _contactsJson;
}
```

### XmlContactsApi

API وهمي بيرجّع معلومات جهات الاتصال كنص XML.

```dart
class XmlContactsApi {
  static const _contactsXml = '''
  <?xml version="1.0"?>
  <contacts>
    <contact>
      <fullname>John Doe (XML)</fullname>
      <email>johndoe@xml.com</email>
      <favourite>false</favourite>
    </contact>
    <contact>
      <fullname>Emma Doe (XML)</fullname>
      <email>emmadoe@xml.com</email>
      <favourite>true</favourite>
    </contact>
    <contact>
      <fullname>Michael Roe (XML)</fullname>
      <email>michaelroe@xml.com</email>
      <favourite>true</favourite>
    </contact>
  </contacts>
  ''';

  const XmlContactsApi();

  String getContactsXml() => _contactsXml;
}
```

### IContactsAdapter

اتفاق (واجهة) بيوحّد المحوّلين وبيطلب منهم ينفّذوا دالة `getContacts()`.

```dart
abstract interface class IContactsAdapter {
  List<Contact> getContacts();
}
```

### JsonContactsAdapter

محوّل بينفّذ دالة `getContacts()`. جوّه الدالة بنجيب معلومات جهات الاتصال من `JsonContactsApi` ونحلّها للنوع المطلوب في الإرجاع.

```dart
class JsonContactsAdapter implements IContactsAdapter {
  const JsonContactsAdapter({
    this.api = const JsonContactsApi(),
  });

  final JsonContactsApi api;

  @override
  List<Contact> getContacts() {
    final contactsJson = api.getContactsJson();
    final contactsList = _parseContactsJson(contactsJson);

    return contactsList;
  }

  List<Contact> _parseContactsJson(String contactsJson) {
    final contactsMap = json.decode(contactsJson) as Map<String, dynamic>;
    final contactsJsonList = contactsMap['contacts'] as List;
    final contactsList = contactsJsonList.map((json) {
      final contactJson = json as Map<String, dynamic>;

      return Contact(
        fullName: contactJson['fullName'] as String,
        email: contactJson['email'] as String,
        favourite: contactJson['favourite'] as bool,
      );
    }).toList();

    return contactsList;
  }
}
```

### XmlContactsAdapter

محوّل بينفّذ دالة `getContacts()`. جوّه الدالة بنجيب معلومات جهات الاتصال من `XmlContactsApi` ونحلّها للنوع المطلوب في الإرجاع.

```dart
class XmlContactsAdapter implements IContactsAdapter {
  const XmlContactsAdapter({
    this.api = const XmlContactsApi(),
  });

  final XmlContactsApi api;

  @override
  List<Contact> getContacts() {
    final contactsXml = api.getContactsXml();
    final contactsList = _parseContactsXml(contactsXml);

    return contactsList;
  }

  List<Contact> _parseContactsXml(String contactsXml) {
    final xmlDocument = XmlDocument.parse(contactsXml);
    final contactsList = <Contact>[];

    for (final xmlElement in xmlDocument.findAllElements('contact')) {
      final fullName = xmlElement.findElements('fullname').single.innerText;
      final email = xmlElement.findElements('email').single.innerText;
      final favouriteString =
          xmlElement.findElements('favourite').single.innerText;
      final favourite = favouriteString.toLowerCase() == 'true';

      contactsList.add(
        Contact(
          fullName: fullName,
          email: email,
          favourite: favourite,
        ),
      );
    }

    return contactsList;
  }
}
```

### المثال

- AdapterExample - بينفّذ مثال الويدجت. الويدجت بيستخدم مكوّن `ContactsSection` اللي محتاج محوّل من نوع `IContactsAdapter` يتحقن له عبر الـ constructor.

```dart
class AdapterExample extends StatelessWidget {
  const AdapterExample();

  @override
  Widget build(BuildContext context) {
    return const ScrollConfiguration(
      behavior: ScrollBehavior(),
      child: SingleChildScrollView(
        padding: EdgeInsets.symmetric(
          horizontal: LayoutConstants.paddingL,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            ContactsSection(
              adapter: JsonContactsAdapter(),
              headerText: 'Contacts from JSON API:',
            ),
            SizedBox(height: LayoutConstants.spaceL),
            ContactsSection(
              adapter: XmlContactsAdapter(),
              headerText: 'Contacts from XML API:',
            ),
          ],
        ),
      ),
    );
  }
}
```

- ContactsSection - بيستخدم المحوّل المتحقن من نوع `IContactsAdapter`. الويدجت مهمّش بنوع المحوّل بس، مش بتنفيذه المحدد. علشان كده نقدر ندي محوّلات مختلفة من نوع `IContactsAdapter` بتحمّل بيانات جهات الاتصال من مصادر مختلفة من غير أي تغيير في الواجهة.

```dart
class ContactsSection extends StatefulWidget {
  final IContactsAdapter adapter;
  final String headerText;

  const ContactsSection({
    required this.adapter,
    required this.headerText,
  });

  @override
  _ContactsSectionState createState() => _ContactsSectionState();
}

class _ContactsSectionState extends State<ContactsSection> {
  final List<Contact> contacts = [];

  void _getContacts() {
    setState(() {
      contacts.addAll(widget.adapter.getContacts());
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
	   // ...
    );
  }
}
```
