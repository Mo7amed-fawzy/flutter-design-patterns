import 'package:flutter/material.dart';

import '../../../constants/constants.dart';
import '../../../design_patterns/template_method/template_method.dart';

class StudentsDataTable extends StatelessWidget {
  final List<Student> students;

  const StudentsDataTable({required this.students});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: DataTable(
        columnSpacing: LayoutConstants.spaceM,
        horizontalMargin: LayoutConstants.marginM,
        headingRowHeight: LayoutConstants.spaceXL,
        dataRowMinHeight: LayoutConstants.spaceXL,
        columns: const <DataColumn>[
          DataColumn(
            label: Text('الاسم', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14.0)),
          ),
          DataColumn(
            label: Text('العمر', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14.0)),
            numeric: true,
          ),
          DataColumn(
            label: Text('الطول', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14.0)),
            numeric: true,
          ),
          DataColumn(
            label: Text('الوزن', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14.0)),
            numeric: true,
          ),
          DataColumn(
            label: Text('مؤشر كتلة الجسم', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14.0)),
            numeric: true,
          ),
        ],
        rows: <DataRow>[
          for (final student in students)
            DataRow(
              cells: <DataCell>[
                DataCell(Text(student.fullName)),
                DataCell(Text(student.age.toString())),
                DataCell(Text(student.height.toString())),
                DataCell(Text(student.weight.toString())),
                DataCell(Text(student.bmi.toStringAsFixed(2), style: const TextStyle(fontWeight: FontWeight.bold))),
              ],
            ),
        ],
      ),
    );
  }
}
