import 'package:flutter/material.dart';

const List<String> days = [
  'Monday',
  'Tuesday',
  'Wedenesday',
  'Thursday',
  'Friday',
  'Saturday',
  'Sunday'
];

String formatTodoTime(TimeOfDay time) {
  final hour = time.hour.toString().padLeft(2, '0');
  final minute = time.minute.toString().padLeft(2, '0');
  return '$hour:$minute';
}

String formatCopyItemText(
  String title,
  String description,
  String notes, {
  String? time,
}) {
  final timeText = (time == null || time.isEmpty) ? 'No time set' : time;
  String text = '''
============================================
Title: $title
Time: $timeText
--------------------------------------------
Description:
$description
--------------------------------------------
Notes:
$notes
============================================
''';
  return text;
}
