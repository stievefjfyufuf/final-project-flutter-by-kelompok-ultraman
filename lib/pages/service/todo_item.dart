import 'package:hive_flutter/hive_flutter.dart';
import 'package:hive/hive.dart';
part 'todo_item.g.dart';

@HiveType(typeId: 0)
class TodoItem {
  @HiveField(0)
  final String title;
  @HiveField(1)
  final String subtitle;
  @HiveField(2)
  final String notes;
  @HiveField(3)
  final List<String> days;
  @HiveField(4)
  bool done = false;
  @HiveField(5)
  final String? time;

  TodoItem(
    this.title,
    this.subtitle,
    this.notes,
    this.done,
    this.days, {
    this.time,
  });
}

//Class lucky
@HiveType(typeId: 1)
class LuckyBox {
  @HiveField(0)
  int countspin = 0;
  @HiveField(1)
  final String infolucky;
  @HiveField(2)
  final String reward;
  @HiveField(3)
  DateTime? lastResetTime;
  LuckyBox(this.countspin, this.infolucky, this.reward, this.lastResetTime);
}
