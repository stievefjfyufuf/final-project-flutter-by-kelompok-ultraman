import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hive/hive.dart';
import 'package:lottie/lottie.dart';
import 'package:schedule/pages/service/todo_item.dart';
import 'package:schedule/pages/setting_pages/settings_model.dart';
import 'package:schedule/pages/todo_pages/todo_page_model.dart';
import 'package:shared_preferences/shared_preferences.dart';

class TodoTile extends StatefulWidget {
  const TodoTile({
    super.key,
    required this.hivekey,
    required this.tiletitle,
    required this.tiledescription,
    required this.tilenotes,
    required this.days,
    required this.checked,
  });

  final int hivekey;
  final String tiletitle;
  final String tiledescription;
  final String tilenotes;
  final List<String> days;
  final bool checked;

  @override
  State<TodoTile> createState() => _TodoTileState();
}

class _TodoTileState extends State<TodoTile> {
  late bool checked;
  int? sumTodoBeDone;
  int? currentLevel;
  int? nextLevel;
  bool isExpanded = false;
  bool isVisible = true; // Control visibility for animation
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  final TextEditingController _notesController = TextEditingController();
  final String _boxName = 'todo_item_box';
  late List<bool> selectedDaysOptions; // Track selected days

  @override
  void initState() {
    super.initState();
    checked = widget.checked;
    _titleController.text = widget.tiletitle;
    _descriptionController.text = widget.tiledescription;
    _notesController.text = widget.tilenotes;
    _loadSetting();
    // Initialize selectedDaysOptions based on widget.days
    selectedDaysOptions = List.generate(days.length, (index) => false);
    for (var day in widget.days) {
      int index = days.indexOf(day);
      if (index != -1) {
        selectedDaysOptions[index] = true; // Mark selected days as true
      }
    }
  }

  Future<void> updateTodo() async {
    var box = await Hive.openBox<TodoItem>(_boxName);
    List<String> selectedDays = [];
    for (int i = 0; i < selectedDaysOptions.length; i++) {
      if (selectedDaysOptions[i]) {
        selectedDays.add(days[i]);
      }
    }
    await box.put(
      widget.hivekey,
      TodoItem(
        _titleController.text,
        _descriptionController.text,
        _notesController.text,
        checked,
        selectedDays,
      ),
    );
    if (mounted) {
      setState(() {}); // Refresh the UI
    }
  }

  Future<void> deleteTodo() async {
    var box = await Hive.openBox<TodoItem>(_boxName);
    if (box.containsKey(widget.hivekey)) {
      await box.delete(widget.hivekey);
      await box.compact(); // Ensure deleted data is actually removed
      print("Todo item deleted: ${widget.hivekey}");
    } else {
      print("Key not found: ${widget.hivekey}");
    }
  }

  Future<void> _loadSetting() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    setState(() {
      sumTodoBeDone = prefs.getInt('sumTodoBeDone') ?? 0;
      currentLevel = prefs.getInt('currentLevel') ?? 0;
      nextLevel = prefs.getInt('nextLevel') ?? 1;
    });
  }

  void dialogReachLevel() {
    showDialog(
      context: context,
      builder: (context) {
        return Stack(
          alignment: Alignment.center,
          children: [
            Positioned.fill(
              child: Lottie.asset(
                'assets/image/congrat3.json',
                fit: BoxFit.cover,
              ),
            ),
            Lottie.asset('assets/image/congrat.json', fit: BoxFit.fill),
            AlertDialog(
                title: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('New Level!',
                        style: TextStyle(fontWeight: FontWeight.w500)),
                    IconButton(
                      onPressed: () {
                        Navigator.of(context).pop();
                      },
                      icon: const Icon(Icons.close_rounded),
                    ),
                  ],
                ),
                alignment: Alignment.center,
                content: Row(
                  children: [
                    Expanded(
                      child: Image.asset(
                        medalLevel[currentLevel ?? 0]['path'],
                        height: 100,
                      ),
                    ),
                    Expanded(child: Text(medalLevel[currentLevel ?? 0]['info']))
                  ],
                )),
          ],
        );
      },
    );
  }

  void addTodoDone() async {
    SharedPreferences perf = await SharedPreferences.getInstance();
    perf.setInt('sumTodoBeDone', sumTodoBeDone! + 1);
    setState(() {
      if (sumTodoBeDone! >= medalLevel[nextLevel!]['exp'] &&
          currentLevel! < medalLevel.length) {
        // Naikkan level hanya jika sumTodoBeDone cukup dan currentLevel belum mencapai batas
        perf.setInt('currentLevel', currentLevel! + 1);
        perf.setInt('nextLevel', nextLevel! + 1);
      }
      if (sumTodoBeDone! == medalLevel[nextLevel!]['exp']) {
        dialogReachLevel();
      }
    });
    _loadSetting();
    print(sumTodoBeDone);
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedOpacity(
      opacity: isVisible ? 1.0 : 0.0,
      duration: const Duration(milliseconds: 300), // Fade-out duration
      child: ListTile(
        style: ListTileStyle.drawer,
        title: Text(
          _titleController.text,
          style: const TextStyle(fontWeight: FontWeight.w400),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(_descriptionController.text),
            if (isExpanded) ...[
              SizedBox(
                child: Text(
                  "Notes: ${_notesController.text}",
                  style: const TextStyle(
                      fontWeight: FontWeight.w300, fontStyle: FontStyle.italic),
                ),
              ),
            ],
          ],
        ),
        leading: Checkbox(
          value: checked,
          onChanged: (value) {
            setState(() {
              checked = value!;
            });
            Future.delayed(const Duration(milliseconds: 500), () {
              updateTodo(); // Update status
            }); // Update status
          },
        ),
        trailing: Wrap(
          spacing: 2.0,
          children: [
            IconButton(
              onPressed: () {
                setState(() {
                  isExpanded = !isExpanded; // Toggle expansion
                });
              },
              icon: Icon(isExpanded ? Icons.expand_less : Icons.expand_more),
            ),
            PopupMenuButton(
              icon: const Icon(Icons.more_vert_rounded),
              itemBuilder: (context) {
                return [
                  PopupMenuItem(
                    onTap: () {
                      showDialog(
                        context: context,
                        builder: (context) {
                          return StatefulBuilder(
                            builder: (context, setState) {
                              return AlertDialog(
                                title: const Text('Edit Item'),
                                scrollable: true,
                                content: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    TextField(
                                      controller: _titleController,
                                      decoration: const InputDecoration(
                                        labelText: 'Title',
                                        hintText: 'Enter title',
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    TextField(
                                      controller: _descriptionController,
                                      maxLines: 5,
                                      minLines: 1,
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
                                    // Filter Chips for Days
                                    Wrap(
                                      spacing: 5.0,
                                      runSpacing: 5.0,
                                      children: List<Widget>.generate(
                                          days.length, (index) {
                                        return FilterChip(
                                          label: Text(days[index]),
                                          selected: selectedDaysOptions[index],
                                          onSelected: (bool selected) {
                                            setState(() {
                                              selectedDaysOptions[index] =
                                                  selected;
                                            });
                                          },
                                        );
                                      }),
                                    ),
                                  ],
                                ),
                                actionsAlignment: MainAxisAlignment.end,
                                actions: [
                                  TextButton(
                                    onPressed: () {
                                      Navigator.of(context).pop();
                                    },
                                    child: const Text('Cancel'),
                                  ),
                                  ElevatedButton(
                                    onPressed: () {
                                      updateTodo(); // Save updated data
                                      Navigator.of(context).pop();
                                    },
                                    child: const Text('Save'),
                                  ),
                                ],
                              );
                            },
                          );
                        },
                      );
                    },
                    child: const Row(
                      children: [
                        Icon(Icons.edit),
                        SizedBox(width: 8),
                        Text('Edit'),
                      ],
                    ),
                  ),
                  //pop up menu
                  PopupMenuItem(
                    onTap: () {
                      setState(() {
                        isVisible = false;
                      });
                      Future.delayed(const Duration(milliseconds: 500), () {
                        deleteTodo();
                      });
                    },
                    child: const Row(
                      children: [
                        Icon(Icons.delete),
                        SizedBox(width: 8),
                        Text('Delete'),
                      ],
                    ),
                  ),
                  PopupMenuItem(
                    child: const Row(
                      children: [
                        Icon(Icons.copy_all_rounded),
                        SizedBox(width: 8),
                        Text('Copy'),
                      ],
                    ),
                    onTap: () {
                      Clipboard.setData(ClipboardData(
                          text: formatCopyItemText(widget.tiletitle,
                              widget.tiledescription, widget.tilenotes)));
                    },
                  )
                ];
              },
            ),
          ],
        ),
        onTap: () {
          setState(() {
            checked = !checked; // Toggle checked status on tap
          });
          Future.delayed(const Duration(milliseconds: 500), () {
            updateTodo(); // Update status
            addTodoDone();
          }); // Update status
        },
      ),
    );
  }
}
