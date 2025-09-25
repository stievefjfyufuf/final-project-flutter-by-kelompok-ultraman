import 'package:hive_flutter/hive_flutter.dart';
import 'package:schedule/pages/service/todo_item.dart';

class TodoServices {
  final String _boxName = 'todo_item_box';

  Future<Box<TodoItem>> get _box async {
    return await Hive.openBox<TodoItem>(_boxName);
  }

  //Create

  Future<void> addTodo(TodoItem todoitem) async {
    var box = await _box;
    await box.add(todoitem);
  }

  //Read

  Future<List<TodoItem>> showTodo() async {
    var box = await _box;
    return box.values.toList();
  }

  //Update

  // Future<void> updateTodo(int index, TodoItem todoitem) async {
  //   var box = await Hive.openBox<TodoItem>(_boxName);
  //   await box.put(index, todoitem);
  // }
  // Future<void> updateTodo2(int id, TodoItem todoitem) async {
  //   var box = await Hive.openBox<TodoItem>(_boxName);
  //   await box.put(id, todoitem);
  // }

  // //Delete

  // Future<void> deleteTodo(int key) async {
  // var box = await Hive.openBox<TodoItem>(_boxName);
  // await box.delete(key);
// }
}

// class LuckyService {
//   final String _luckyBoxName = 'lucky_box';

//   Future<Box<LuckyBox>> get _box async {
//     return await Hive.box<LuckyBox>(_luckyBoxName);
//   }
// }
