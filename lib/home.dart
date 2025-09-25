import 'package:flutter/material.dart';
import 'package:schedule/pages/done_pages/done_page.dart';
import 'package:schedule/pages/lucky_page/lucky_page.dart';
import 'package:schedule/pages/setting_pages/setting_pages.dart';
import 'package:schedule/pages/todo_pages/todo_page.dart';

class Home extends StatefulWidget {
  const Home({super.key});
  @override
  createState() => _Home();
}

class _Home extends State<Home> {
  int currentIndex = 0;
  List<Widget> pages = [
    const TodoPage(),
    const DonePage(),
    const LuckyPage(),
    const SettingPages(),
  ];
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: pages[currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        currentIndex: currentIndex,
        onTap: (value) {
          setState(() {
            currentIndex = value;
          });
        },
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.check_box_outline_blank_rounded),
            label: 'Todo',
            activeIcon: Icon(Icons.check_box_rounded),
            tooltip: 'Todo List'
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.done_outline_rounded),
            label: 'Done',
            activeIcon: Icon(Icons.done_rounded),
            tooltip: 'Done List'
          ),BottomNavigationBarItem(
            icon: Icon(Icons.light_mode_outlined),
            label: 'Lucky',
            activeIcon: Icon(Icons.light_mode),
            tooltip: 'I Am Lucky'
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.settings_outlined),
            label: 'Settings',
            activeIcon: Icon(Icons.settings),
            tooltip: 'Settings'
          ),
          
        ],
      ),
    );
  }
}
