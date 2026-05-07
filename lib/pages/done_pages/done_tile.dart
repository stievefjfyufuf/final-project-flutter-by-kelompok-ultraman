import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hive/hive.dart';
import 'package:schedule/pages/service/todo_item.dart';
import 'package:schedule/pages/todo_pages/todo_page_model.dart';
import 'package:shared_preferences/shared_preferences.dart';

class DoneTile extends StatefulWidget {
  const DoneTile({
    super.key,
    required this.hivekey,
    required this.tiletitle,
    required this.tiledescription,
    required this.tilenotes,
    required this.days,
    required this.checked,
    this.time,
  });

  final int hivekey;
  final String tiletitle;
  final String tiledescription;
  final String tilenotes;
  final List<String> days;
  final bool checked;
  final String? time;

  @override
  State<DoneTile> createState() => _DoneTileState();
}

class _DoneTileState extends State<DoneTile> {
  late bool checked;
  int? sumTodoBeDone;
  bool isExpanded = false;
  bool isVisible = true; // Control visibility for animation
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  final TextEditingController _notesController = TextEditingController();
  String? _selectedTime;
  final String _boxName = 'todo_item_box';
  late List<bool> selectedDaysOptions; // Track selected days

  @override
  void initState() {
    super.initState();
    checked = widget.checked;
    _titleController.text = widget.tiletitle;
    _descriptionController.text = widget.tiledescription;
    _notesController.text = widget.tilenotes;
    _selectedTime = widget.time;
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
        time: _selectedTime,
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
    });
  }

  void addTodoDone() async {
    SharedPreferences perf = await SharedPreferences.getInstance();
    setState(() {
      perf.setInt('sumTodoBeDone', sumTodoBeDone! + 1);
    });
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
            if (_selectedTime != null && _selectedTime!.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.access_time_rounded, size: 14),
                    const SizedBox(width: 4),
                    Text(_selectedTime!),
                  ],
                ),
              ),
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
                                    ListTile(
                                      contentPadding: EdgeInsets.zero,
                                      leading:
                                          const Icon(Icons.access_time_rounded),
                                      title: const Text('Time'),
                                      subtitle:
                                          Text(_selectedTime ?? 'No time set'),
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
                              widget.tiledescription, widget.tilenotes,
                              time: _selectedTime)));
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
          }); // Update status
        },
      ),
    );
  }
}
