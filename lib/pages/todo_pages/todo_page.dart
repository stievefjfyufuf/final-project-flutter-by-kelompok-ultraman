import 'dart:math';
import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:schedule/pages/ai/ai_chat_sheet.dart';
import 'package:schedule/pages/lucky_page/lucky_model.dart';
import 'package:schedule/pages/notfound_loading_other_pages/noitem_page.dart';
//import 'package:schedule/pages/service/services.dart';
import 'package:schedule/pages/service/todo_item.dart';
import 'package:schedule/pages/todo_pages/todo_page_model.dart';
import 'package:schedule/pages/todo_pages/todo_tile.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:schedule/pages/setting_pages/settings_model.dart';

class TodoPage extends StatefulWidget {
  const TodoPage({super.key});

  @override
  createState() => _TodoPage();
}

class _TodoPage extends State<TodoPage> {
  List<bool> selectedOptions = [
    false,
    false,
    false,
    false,
    false,
    false,
    false
  ];
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  final TextEditingController _notesController = TextEditingController();
  final TextEditingController _searchController = TextEditingController();
  String? _selectedTime;
  bool isScroll = true;
  List<String> selectedDays = [];
  //final TodoServices _services = TodoServices();
  final String _boxName = 'todo_item_box';
  //setting load
  int? themeSettingSelected;
  bool? dailyReset;
  bool? addToTopOflist;
  bool? enableSound;
  DateTime now = DateTime.now();
  int? currentDate;

  void isDayChange() async {
    var prefs = await SharedPreferences.getInstance();
    currentDate = prefs.getInt('date') ?? now.day;
    dailyReset = prefs.getBool('daily_reset') ?? true;
    if (currentDate != now.day && dailyReset == true) {
      final box = Hive.box<TodoItem>(_boxName);

      for (var key in box.keys) {
        final todoItem = box.get(key) as TodoItem;
        if (todoItem.done) {
          final updatedItem = TodoItem(
            todoItem.title,
            todoItem.subtitle,
            todoItem.notes,
            false, // Set 'done' to false
            todoItem.days,
            time: todoItem.time,
          );
          await box.put(key, updatedItem);
        }
      }

      setState(() {});
      prefs.setInt('date', now.day);
    }
  }

  // Fungsi untuk menambah data
  void adddata(String title, String subtitle, String notes, List<String> days,
      bool done, String? time) async {
    final todoItem = TodoItem(title, subtitle, notes, done, days, time: time);
    final box = Hive.box<TodoItem>(_boxName);
    await box.add(todoItem); // Hive akan menetapkan key otomatis
    setState(() {});
  }

  Future<void> pickTodoTime(StateSetter dialogSetState) async {
    final now = TimeOfDay.now();
    final pickedTime = await showTimePicker(
      context: context,
      initialTime: _selectedTime == null
          ? now
          : TimeOfDay(
              hour: int.tryParse(_selectedTime!.split(':').first) ?? now.hour,
              minute:
                  int.tryParse(_selectedTime!.split(':').last) ?? now.minute,
            ),
    );

    if (pickedTime == null) {
      return;
    }

    dialogSetState(() {
      _selectedTime = formatTodoTime(pickedTime);
    });
  }

  void showAiChat() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (context) => const AiChatSheet(),
    );
  }

  void showAddTodoDialog() {
    _selectedTime = null;
    showDialog(
      context: context,
      builder: (context) {
        final List<bool> selectedOptions2 = [
          false,
          false,
          false,
          false,
          false,
          false,
          false
        ];
        List<String> selectedDays2 = [];
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              title: const Text('New Item'),
              scrollable: true,
              content: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Wrap(
                    spacing: 5.0,
                    runSpacing: 5.0,
                    children: List<Widget>.generate(days.length, (int index) {
                      return FilterChip(
                        label: Text(days[index]),
                        selected: selectedOptions2[index],
                        onSelected: (bool selected) {
                          setState(() {
                            selectedOptions2[index] = selected;
                            if (selected) {
                              selectedDays2.add(days[index]);
                            } else {
                              selectedDays2.remove(days[index]);
                            }
                          });
                        },
                      );
                    }),
                  ),
                  TextField(
                    controller: _titleController,
                    onChanged: (value) {
                      setState(() {});
                    },
                    decoration: const InputDecoration(
                      labelText: 'Title',
                      hintText: 'Enter title',
                    ),
                  ),
                  if (_titleController.text.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    TextField(
                      controller: _descriptionController,
                      maxLines: 5,
                      minLines: 1,
                      keyboardType: TextInputType.multiline,
                      decoration: const InputDecoration(
                        labelText: 'Description',
                        hintText: 'Enter description',
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: _notesController,
                      decoration: const InputDecoration(
                        labelText: 'Notes',
                        hintText: 'Add some reminder',
                      ),
                    ),
                    const SizedBox(height: 8),
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: const Icon(Icons.access_time_rounded),
                      title: const Text('Time'),
                      subtitle: Text(_selectedTime ?? 'No time set'),
                      trailing: _selectedTime == null
                          ? null
                          : IconButton(
                              icon: const Icon(Icons.close),
                              onPressed: () {
                                setState(() {
                                  _selectedTime = null;
                                });
                              },
                            ),
                      onTap: () => pickTodoTime(setState),
                    ),
                  ],
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    _clearNewTodoFields();
                    Navigator.of(context).pop();
                  },
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  onPressed: (_titleController.text.isNotEmpty)
                      ? () {
                          adddata(
                            _titleController.text,
                            _descriptionController.text,
                            _notesController.text,
                            selectedDays2,
                            false,
                            _selectedTime,
                          );
                          _clearNewTodoFields();
                          Navigator.of(context).pop();
                        }
                      : null,
                  child: const Text('Save'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _clearNewTodoFields() {
    _titleController.clear();
    _descriptionController.clear();
    _notesController.clear();
    _selectedTime = null;
  }

  @override
  void initState() {
    super.initState();
    _searchController.addListener(() {
      setState(() {});
    });
    _loadSetting();
    isDayChange();
  }

  void showInfoLevel() {
    final progressBox = Hive.box<dynamic>(levelProgressBoxName);

    showDialog(
      context: context,
      builder: (context) {
        return ValueListenableBuilder<Box<dynamic>>(
          valueListenable: progressBox.listenable(),
          builder: (context, box, _) {
            final levelProgress = readLevelProgress(box);
            final currentMedal = levelProgress.currentMedal;

            return AlertDialog(
              title: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(currentMedal['medal'] as String),
                  IconButton(
                    onPressed: () {
                      Navigator.of(context).pop();
                    },
                    icon: const Icon(Icons.close_rounded),
                  ),
                ],
              ),
              content: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  Expanded(
                    child: Image.asset(
                      currentMedal['path'] as String,
                      height: 100,
                    ),
                  ),
                  Expanded(child: Text(currentMedal['info'] as String))
                ],
              ),
              actions: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: LinearProgressIndicator(
                    minHeight: 10,
                    value: levelProgress.progressValue,
                  ),
                ),
                const SizedBox(
                  height: 5,
                ),
                Text(levelProgress.progressText)
              ],
            );
          },
        );
      },
    );
  }

  Future<void> _loadSetting() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    if (!mounted) {
      return;
    }
    setState(() {
      dailyReset = prefs.getBool('daily_reset') ?? true;
      addToTopOflist = prefs.getBool('addToTopOflist') ?? true;
      enableSound = prefs.getBool('enable_Sound') ?? true;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        body: CustomScrollView(
          slivers: [
            SliverAppBar(
              title: const Text('ToDo'),
              centerTitle: false,
              actions: [
                ValueListenableBuilder<Box<dynamic>>(
                  valueListenable:
                      Hive.box<dynamic>(levelProgressBoxName).listenable(),
                  builder: (context, box, _) {
                    final levelProgress = readLevelProgress(box);
                    final currentMedal = levelProgress.currentMedal;

                    return Padding(
                      padding: const EdgeInsets.only(right: 10),
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(elevation: 0.0),
                        onPressed: showInfoLevel,
                        child: Row(
                          children: [
                            Text(currentMedal['medal'] as String),
                            const SizedBox(
                              width: 10,
                            ),
                            Container(
                              padding: const EdgeInsets.only(top: 5, bottom: 5),
                              child: Image.asset(
                                currentMedal['path'] as String,
                                height: 20,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ],
              expandedHeight: 120,
              floating: true,
              pinned: true,
              flexibleSpace: FlexibleSpaceBar(
                background: Padding(
                  padding: const EdgeInsets.only(
                      top: 85, right: 10, left: 10, bottom: 10),
                  child: SearchBar(
                    controller: _searchController,
                    trailing: [
                      if (_searchController.text.isNotEmpty)
                        IconButton(
                          icon: const Icon(Icons.close),
                          onPressed: () {
                            _searchController.clear();
                            setState(() {});
                          },
                        ),
                    ],
                    backgroundColor: WidgetStateColor.transparent,
                    elevation: const WidgetStatePropertyAll(0),
                    shape: WidgetStatePropertyAll(RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10))),
                    leading: const Icon(Icons.search),
                    hintText: 'Search something',
                  ),
                ),
              ),
            ),
            // FilterChip
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(10.0),
                child: Wrap(
                  spacing: 5.0,
                  alignment: WrapAlignment.center,
                  runSpacing: 5.0,
                  children: List<Widget>.generate(days.length, (int index) {
                    return FilterChip(
                      label: Text(days[index]),
                      selected: selectedOptions[index],
                      onSelected: (bool selected) {
                        setState(() {
                          selectedOptions[index] = selected;
                          if (selected) {
                            selectedDays.add(days[index]);
                          } else {
                            selectedDays.remove(days[index]);
                          }
                        });
                      },
                    );
                  }),
                ),
              ),
            ),
            // Todo List
            SliverList(
              delegate: SliverChildBuilderDelegate(
                (context, index) {
                  return ValueListenableBuilder(
                    valueListenable: Hive.box<TodoItem>(_boxName).listenable(),
                    builder: (context, box, _) {
                      if (box.isEmpty) {
                        return const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            NoitemPage(
                              title: 'No Todo',
                            ),
                          ],
                        );
                      }
                      // Filter berdasarkan pilihan hari dan teks pencarian
                      final filteredItems = box.toMap().entries.where((entry) {
                        final todoItem = entry.value;
                        final titleMatches = todoItem.title
                            .toLowerCase()
                            .contains(_searchController.text.toLowerCase());
                        final descriptionMatches = todoItem.subtitle
                            .toLowerCase()
                            .contains(_searchController.text.toLowerCase());
                        final dayMatches = selectedDays.isEmpty ||
                            todoItem.days
                                .any((day) => selectedDays.contains(day));
                        return (titleMatches || descriptionMatches) &&
                            dayMatches &&
                            !todoItem.done;
                      }).toList();

                      if (filteredItems.isEmpty) {
                        return const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            NoitemPage(
                              title: 'No Todo',
                            ),
                          ],
                        );
                      }
                      //Sorting new to top
                      (addToTopOflist == true)
                          ? filteredItems.sort((a, b) => b.key.compareTo(a.key))
                          : filteredItems
                              .sort((b, a) => b.key.compareTo(a.key));
                      //Random list to rewarded
                      int numberRandom = Random().nextInt(filteredItems.length);
                      rewardedItem = filteredItems[numberRandom].value.title;
                      //print(rewardedItem);
                      return ListView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: filteredItems.length,
                        itemBuilder: (context, index) {
                          final todoItem = filteredItems[index].value;
                          final hiveKey = filteredItems[index].key;

                          return TodoTile(
                            key: ValueKey(hiveKey),
                            hivekey: hiveKey,
                            tiletitle: todoItem.title,
                            tiledescription: todoItem.subtitle,
                            tilenotes: todoItem.notes,
                            days: todoItem.days,
                            checked: todoItem.done,
                            time: todoItem.time,
                            //onDelete: () => deletedata(hiveKey),
                          );
                        },
                      );
                    },
                  );
                },
                childCount: 1,
              ),
            ),
          ],
        ),

        // Tombol floating untuk AI dan menambah data
        floatingActionButton: (isScroll)
            ? Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  FloatingActionButton.small(
                    heroTag: 'ai_chat_button',
                    onPressed: showAiChat,
                    tooltip: 'AI Todo Assistant',
                    child: const Icon(Icons.auto_awesome_rounded),
                  ),
                  const SizedBox(height: 12),
                  FloatingActionButton(
                    heroTag: 'add_todo_button',
                    onPressed: showAddTodoDialog,
                    child: const Icon(Icons.add),
                  ),
                ],
              )
            : null);
  }
}
