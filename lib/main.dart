import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:schedule/home.dart';
import 'package:schedule/pages/service/todo_item.dart';
import 'package:schedule/pages/setting_pages/settings_model.dart';
import 'package:schedule/pages/theme/theme.dart';
import 'package:provider/provider.dart';
import 'package:schedule/pages/theme/theme_provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Hive.initFlutter();
  Hive.registerAdapter(TodoItemAdapter());
  Hive.registerAdapter(LuckyBoxAdapter());
  await Hive.openBox<TodoItem>('todo_item_box');
  await Hive.openBox<LuckyBox>('lucky_box');
  await Hive.openBox<dynamic>(levelProgressBoxName);
  await migrateLevelProgressFromPreferences(
    fallbackCompletedTasks: Hive.box<TodoItem>('todo_item_box')
        .values
        .where((item) => item.done)
        .length,
  );

  runApp(
    ChangeNotifierProvider(
      create: (context) => ThemeProvider(),
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: lightTheme,
      darkTheme: darkTheme,
      themeMode: themeProvider.themeMode,
      home: const Home(),
    );
  }
}
