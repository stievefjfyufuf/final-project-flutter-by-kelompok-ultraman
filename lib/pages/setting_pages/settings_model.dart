import 'package:flutter/material.dart';


//List tile without toggle button
class ItemSetting2 extends StatefulWidget {
  const ItemSetting2(
      {super.key,
      required this.iconSettings,
      required this.labelSettings,
      this.information = '',
      required this.onTap});

  final String labelSettings;
  final Icon iconSettings;
  final String information;
  final VoidCallback onTap;

  @override
  State<ItemSetting2> createState() => _ItemSetting2State();
}

class _ItemSetting2State extends State<ItemSetting2> {
  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: widget.iconSettings,
      subtitle:
          (widget.information.isNotEmpty) ? Text(widget.information) : null,
      title: Text(widget.labelSettings),
      onTap: widget.onTap,
    );
  }
}


String messageToconfirmDelete = 'Are you sure you want to delete all data?All data will be permanently lost and cannot be recovered.';

final List<Map<String, dynamic>> medalLevel = [
  {
    'level': 1,
    'path': 'assets/level/Level-1.png',
    'medal': 'Newbie',
    'info': 'A beginner taking their first steps.',
    'exp': 0, // Mulai dari 0 untuk level pertama
  },
  {
    'level': 2,
    'path': 'assets/level/Level-2.png',
    'medal': 'Progressive',
    'info': 'Starting to show consistent progress.',
    'exp': 5, // Harus menyelesaikan 5 to-do untuk naik ke level ini
  },
  {
    'level': 3,
    'path': 'assets/level/Level-3.png',
    'medal': 'Developer',
    'info': 'Building skills and expanding horizons.',
    'exp': 50, // Total to-do untuk mencapai level ini
  },
  {
    'level': 4,
    'path': 'assets/level/Level-4.png',
    'medal': 'Expert',
    'info': 'Demonstrating advanced knowledge and ability.',
    'exp': 150, // Total to-do untuk mencapai level ini
  },
  {
    'level': 5,
    'path': 'assets/level/Level-5.png',
    'medal': 'Master',
    'info': 'Achieving mastery through dedication and hard work.',
    'exp': 300, // Total to-do untuk mencapai level ini
  },
  {
    'level': 6,
    'path': 'assets/level/Level-6.png',
    'medal': 'Grandmaster',
    'info': 'Reaching elite status with exceptional expertise.',
    'exp': 500, // Total to-do untuk mencapai level ini
  },
  {
    'level': 7,
    'path': 'assets/level/Level-7.png',
    'medal': 'Legend',
    'info': 'Becoming a symbol of greatness and inspiration.',
    'exp': 620, // Total to-do untuk mencapai level ini
  },
  {
    'level': 8,
    'path': 'assets/level/Level-8.png',
    'medal': 'Mythic',
    'info': 'Transcending the ordinary with mythical achievements.',
    'exp': 750, // Total to-do untuk mencapai level ini
  },
  {
    'level': 9,
    'path': 'assets/level/Level-9.png',
    'medal': 'Immortal',
    'info': 'Leaving a lasting legacy that stands the test of time.',
    'exp': 900, // Total to-do untuk mencapai level ini
  },
  {
    'level': 10,
    'path': 'assets/level/Level-10.png',
    'medal': 'Eternal',
    'info': 'Achieving the ultimate level of timeless greatness.',
    'exp': 1500, // Total to-do untuk mencapai level ini
  },
];
