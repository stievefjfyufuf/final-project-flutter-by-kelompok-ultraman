const List<String> days = [
  'Monday',
  'Tuesday',
  'Wedenesday',
  'Thursday',
  'Friday',
  'Saturday',
  'Sunday'
];

String formatCopyItemText(String title, String description, String notes) {
  String text = '''
============================================
📋 Title: $title
--------------------------------------------
📝 Description:
$description
--------------------------------------------
🗒️ Notes:
$notes
============================================
''';
  return text;
}

