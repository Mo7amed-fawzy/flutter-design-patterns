import 'package:flutter/material.dart';

import '../../../constants/constants.dart';
import '../../../design_patterns/template_method/template_method.dart';
import '../../../themes.dart';
import '../../platform_specific/platform_button.dart';
import 'students_data_table.dart';

class StudentsSection extends StatefulWidget {
  final StudentsBmiCalculator bmiCalculator;
  final String headerText;

  const StudentsSection({required this.bmiCalculator, required this.headerText});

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
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(widget.headerText),
        const SizedBox(height: LayoutConstants.spaceM),
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 500),
          child: _StudentsSectionContent(students: students, onPressed: _calculateBmiAndGetStudentsData),
        ),
      ],
    );
  }
}

class _StudentsSectionContent extends StatelessWidget {
  final List<Student> students;
  final VoidCallback onPressed;

  const _StudentsSectionContent({required this.students, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return students.isEmpty
        ? PlatformButton(
            materialColor: appPrimary,
            materialTextColor: Colors.white,
            onPressed: onPressed,
            text: "احسب مؤشر كتلة الجسم وهات بيانات الطلاب",
          )
        : StudentsDataTable(students: students);
  }
}
