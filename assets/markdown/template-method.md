## مخطط الكلاس

![مخطط كلاس طريقة القالب](resource:assets/images/template_method/template_method.png)

## التنفيذ

### مخطط الكلاس

مخطط الكلاس اللي تحت بيوضّح تنفيذ نمط **طريقة القالب**.

![مخطط تنفيذ نمط طريقة القالب](resource:assets/images/template_method/template_method_implementation.png)

الكلاس الرئيسي في المخطط هو `StudentsBmiCalculator`. وظيفته الأساسية إنه يعرّف قالب لخوارزمية حساب الـBMI اللي بترجّع قائمة من كائنات `Student` (ومع كل طالب الـBMI المحسوب بتاعه) كنتيجة عبر الميثود `calculateBmiAndReturnStudentList()`. الكلاس المجرّد ده بيُستخدم كقالب للتنفيذات المحددة لخوارزمية حساب BMI بتاع الطلبة - `StudentsXmlBmiCalculator` و`StudentsJsonBmiCalculator` و`TeenageStudentsJsonBmiCalculator`. `StudentsXmlBmiCalculator` بيستخدم `XmlStudentsApi` عشان يجيب معلومات الطلبة كنص XML ويرجّعها كقائمة من كائنات `Student` عبر الميثود المعاد كتابتها `getStudentsData()`. والتنفيذين التانيين (`StudentsJsonBmiCalculator` و`TeenageStudentsJsonBmiCalculator`) بيستخدموا `JsonStudentsApi` عشان يجيبوا معلومات الطلبة بصيغة JSON ويرجّعوا البيانات بعد تحليلها عبر الميثود المعاد كتابتها `getStudentsData()`. بس `TeenageStudentsJsonBmiCalculator` كمان بيعيد تنفيذ (يتجاوز) ميثود الـhook `doStudentsFiltering()` عشان يستبعد الطلبة اللي مش مراهقين قبل حساب قيم الـBMI. وويدجت الواجهة `StudentsSection` بيستخدم تجريد `StudentsBmiCalculator` عشان يجيب النتائج المحسوبة ويعرضها في ويدجت `TemplateMethodExample`.

### StudentsBmiCalculator

كلاس مجرّد (قالب) لخوارزمية حساب الـBMI. الخوارزمية مكوّنة من عدة خطوات:

1.  جلب بيانات الطلبة - `getStudentsData()`;
2.  فلترة الطلبة (لو لازم) - `doStudentsFiltering()`;
3.  حساب الـBMI لكل طالب - ``calculateStudentsBmi()`;
4.  إرجاع بيانات الطلبة - `return studentList`.

الخطوة الأولى إلزامية ولازم تتنفّذ في كل تنفيذ محدد لحاسبة BMI الطلبة - يعني الميثود `getStudentsData()` مجرّدة ولازم الكلاس الفرعي يعيد كتابتها. خطوة فلترة الطلبة اختيارية، وممكن الكلاس الفرعي يعيد كتابتها. عشان كده الميثود `doStudentsFiltering()` ليها تنفيذ افتراضي ما بيغيّرش مسار الخوارزمية في الوضع الافتراضي - النوع ده من الميثودز بيسمّوه ميثود **hook**. باقي الخطوات متعرّفة في قالب الخوارزمية نفسه، ومشتركة بين كل التنفيذات وممكن تتغيّر.

```dart
abstract class StudentsBmiCalculator {
  const StudentsBmiCalculator();

  List<Student> calculateBmiAndReturnStudentList() {
    var studentList = getStudentsData();
    studentList = doStudentsFiltering(studentList);
    _calculateStudentsBmi(studentList);
    return studentList;
  }

  void _calculateStudentsBmi(List<Student> studentList) {
    for (final student in studentList) {
      student.bmi = _calculateBmi(student.height, student.weight);
    }
  }

  double _calculateBmi(double height, int weight) {
    return weight / math.pow(height, 2);
  }

  // Hook methods
  @protected
  List<Student> doStudentsFiltering(List<Student> studentList) {
    return studentList;
  }

  // Abstract methods
  @protected
  List<Student> getStudentsData();
}
```

### StudentsXmlBmiCalculator

تنفيذ محدد لخوارزمية حساب الـBMI بيستخدم `XmlStudentsApi` عشان يجيب البيانات وينفّذ الميثود `getStudentsData()`.

```dart
class StudentsXmlBmiCalculator extends StudentsBmiCalculator {
  const StudentsXmlBmiCalculator({
    this.api = const XmlStudentsApi(),
  });

  final XmlStudentsApi api;

  @override
  @protected
  List<Student> getStudentsData() {
    final studentsXml = api.getStudentsXml();
    final xmlDocument = XmlDocument.parse(studentsXml);
    final studentsList = <Student>[];

    for (final xmlElement in xmlDocument.findAllElements('student')) {
      final fullName = xmlElement.findElements('fullname').single.innerText;
      final age = int.parse(xmlElement.findElements('age').single.innerText);
      final height =
          double.parse(xmlElement.findElements('height').single.innerText);
      final weight =
          int.parse(xmlElement.findElements('weight').single.innerText);

      studentsList.add(
        Student(
          fullName: fullName,
          age: age,
          height: height,
          weight: weight,
        ),
      );
    }

    return studentsList;
  }
}
```

### StudentsJsonBmiCalculator

تنفيذ محدد لخوارزمية حساب الـBMI بيستخدم `JsonStudentsApi` عشان يجيب البيانات وينفّذ الميثود `getStudentsData()`.

```dart
class StudentsJsonBmiCalculator extends StudentsBmiCalculator {
  const StudentsJsonBmiCalculator({
    this.api = const JsonStudentsApi(),
  });

  final JsonStudentsApi api;

  @override
  @protected
  List<Student> getStudentsData() {
    final studentsJson = api.getStudentsJson();
    final studentsMap = json.decode(studentsJson) as Map<String, dynamic>;
    final studentsJsonList = studentsMap['students'] as List;
    final studentsList = studentsJsonList.map((json) {
      final studentJson = json as Map<String, dynamic>;

      return Student(
        fullName: studentJson['fullName'] as String,
        age: studentJson['age'] as int,
        height: studentJson['height'] as double,
        weight: studentJson['weight'] as int,
      );
    }).toList();

    return studentsList;
  }
}
```

### TeenageStudentsJsonBmiCalculator

تنفيذ محدد لخوارزمية حساب الـBMI بيستخدم `JsonStudentsApi` عشان يجيب البيانات وينفّذ الميثود `getStudentsData()`. وزيادة على كده، ميثود الـhook `doStudentsFiltering()` اتعاد كتابتها عشان تستبعد الطلبة اللي مش مراهقين.

```dart
class TeenageStudentsJsonBmiCalculator extends StudentsBmiCalculator {
  const TeenageStudentsJsonBmiCalculator({
    this.api = const JsonStudentsApi(),
  });

  final JsonStudentsApi api;

  @override
  @protected
  List<Student> getStudentsData() {
    final studentsJson = api.getStudentsJson();
    final studentsMap = json.decode(studentsJson) as Map<String, dynamic>;
    final studentsJsonList = studentsMap['students'] as List;
    final studentsList = studentsJsonList.map((json) {
      final studentJson = json as Map<String, dynamic>;

      return Student(
        fullName: studentJson['fullName'] as String,
        age: studentJson['age'] as int,
        height: studentJson['height'] as double,
        weight: studentJson['weight'] as int,
      );
    }).toList();

    return studentsList;
  }

  @override
  @protected
  List<Student> doStudentsFiltering(List<Student> studentList) {
    return studentList
        .where((student) => student.age > 12 && student.age < 20)
        .toList();
  }
}
```

### Student

كلاس بسيط لتخزين معلومات الطالب.

```dart
class Student {
  final String fullName;
  final int age;
  final double height;
  final int weight;
  late final double bmi;

  Student({
    required this.fullName,
    required this.age,
    required this.height,
    required this.weight,
  });
}
```

### JsonStudentsApi

API وهمي بيرجّع معلومات الطلبة كنص JSON.

```dart
class JsonStudentsApi {
  static const _studentsJson = '''
  {
    "students": [
      {
        "fullName": "John Doe (JSON)",
        "age": 12,
        "height": 1.62,
        "weight": 53
      },
      {
        "fullName": "Emma Doe (JSON)",
        "age": 15,
        "height": 1.55,
        "weight": 50
      },
      {
        "fullName": "Michael Roe (JSON)",
        "age": 18,
        "height": 1.85,
        "weight": 89
      },
      {
        "fullName": "Emma Roe (JSON)",
        "age": 20,
        "height": 1.66,
        "weight": 79
      }
    ]
  }
  ''';

  const JsonStudentsApi();

  String getStudentsJson() => _studentsJson;
}
```

### XmlStudentsApi

API وهمي بيرجّع معلومات الطلبة كنص XML.

```dart
class XmlStudentsApi {
  static const _studentsXml = '''
  <?xml version="1.0"?>
  <students>
    <student>
      <fullname>John Doe (XML)</fullname>
      <age>12</age>
      <height>1.62</height>
      <weight>53</weight>
    </student>
    <student>
      <fullname>Emma Doe (XML)</fullname>
      <age>15</age>
      <height>1.55</height>
      <weight>50</weight>
    </student>
    <student>
      <fullname>Michael Roe (XML)</fullname>
      <age>18</age>
      <height>1.85</height>
      <weight>89</weight>
    </student>
    <student>
      <fullname>Emma Roe (XML)</fullname>
      <age>20</age>
      <height>1.66</height>
      <weight>79</weight>
    </student>
  </students>
  ''';

  const XmlStudentsApi();

  String getStudentsXml() => _studentsXml;
}
```

### مثال

- TemplateMethodExample - بينفّذ ويدجت المثال. الويدجت ده بيستخدم مكوّن `StudentsSection` اللي بيطلب حاسبة BMI محددة من نوع `StudentsBmiCalculator` تتقدّم له عبر الكونستركتور. في المثال ده حقنّا ثلاث تنفيذات مختلفة لحاسبة الـBMI (`StudentsXmlBmiCalculator` و`StudentsJsonBmiCalculator` و`TeenageStudentsJsonBmiCalculator`) بيورثوا من نفس القالب (الكلاس الأساسي) - `StudentsBmiCalculator` - في ثلاث ويدجتات مختلفة من `StudentsSection`.

```dart
class TemplateMethodExample extends StatelessWidget {
  const TemplateMethodExample();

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
            StudentsSection(
              bmiCalculator: StudentsXmlBmiCalculator(),
              headerText: 'Students from XML data source:',
            ),
            SizedBox(height: LayoutConstants.spaceL),
            StudentsSection(
              bmiCalculator: StudentsJsonBmiCalculator(),
              headerText: 'Students from JSON data source:',
            ),
            SizedBox(height: LayoutConstants.spaceL),
            StudentsSection(
              bmiCalculator: TeenageStudentsJsonBmiCalculator(),
              headerText: 'Students from JSON data source (teenagers only):',
            ),
          ],
        ),
      ),
    );
  }
}
```

- StudentsSection - بيستخدم حاسبة الـBMI المحقونة من نوع `StudentsBmiCalculator`. الويدجت مش فارق معاه التنفيذ المحدد لحاسبة الـBMI طول ما بيستخدم (بيورث من) نفس القالب (الكلاس الأساسي). وده بيخلّينا نقدّم خوارزميات/تنفيذات مختلفة لحساب BMI الطلبة من غير أي تغيير في كود الواجهة.

```dart
class StudentsSection extends StatefulWidget {
  final StudentsBmiCalculator bmiCalculator;
  final String headerText;

  const StudentsSection({
    required this.bmiCalculator,
    required this.headerText,
  });

  @override
  _StudentsSectionState createState() => _StudentsSectionState();
}

class _StudentsSectionState extends State<StudentsSection> {
  final List<Student> students = [];

  void _calculateBmiAndGetStudentsData() {
    setState(() {
      students.addAll(widget.bmiCalculator.calculateBmiAndReturnStudentList());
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
