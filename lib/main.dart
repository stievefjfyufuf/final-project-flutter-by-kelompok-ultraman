import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:schedule/home.dart';
import 'package:schedule/pages/service/todo_item.dart';
import 'package:provider/provider.dart';
import 'package:schedule/pages/theme/theme_provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized(); 
  await Hive.initFlutter();
  Hive.registerAdapter(TodoItemAdapter());
  Hive.registerAdapter(LuckyBoxAdapter());
  await Hive.openBox<TodoItem>('todo_item_box');
  await Hive.openBox<LuckyBox>('lucky_box');
  
  runApp(
    ChangeNotifierProvider(
      create: (context) => ThemeProvider(),
      child: const MyApp(),
    )
  );
     
}

class MyApp extends StatelessWidget{
  const MyApp({super.key});
  @override
  Widget build(BuildContext context){
    return MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: Provider.of<ThemeProvider>(context).themeData,
    //themeMode: Provider.of<ThemeProvider>(context).themeMode,
    home: const Home(),);
  }
}
