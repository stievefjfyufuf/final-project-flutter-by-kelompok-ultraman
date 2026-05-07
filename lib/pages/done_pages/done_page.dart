import 'dart:math';

import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:schedule/pages/lucky_page/lucky_model.dart';
import 'package:schedule/pages/notfound_loading_other_pages/noitem_page.dart';
//import 'package:schedule/pages/service/services.dart';
import 'package:schedule/pages/service/todo_item.dart';
import 'package:schedule/pages/todo_pages/todo_page_model.dart';
import 'package:schedule/pages/done_pages/done_tile.dart';
import 'package:shared_preferences/shared_preferences.dart';

class DonePage extends StatefulWidget {
  const DonePage({super.key});

  @override
  createState() => _DonePage();
}

class _DonePage extends State<DonePage> {
  List<bool> selectedOptions = [
    false,
    false,
    false,
    false,
    false,
    false,
    false
  ];
  final TextEditingController _searchController = TextEditingController();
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

  @override
  void initState() {
    super.initState();
    _searchController.addListener(() {
      setState(() {});
    });
    _loadSetting();
    isDayChange();
  }

  Future<void> _loadSetting() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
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
            title: const Text('Done'),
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
                            title: 'Nothing Done',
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
                          todoItem.done;
                    }).toList();

                    if (filteredItems.isEmpty) {
                      return const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          NoitemPage(
                            title: 'Nothing Done',
                          ),
                        ],
                      );
                    }
                    //Sorting new to top
                    (addToTopOflist == true)
                        ? filteredItems.sort((a, b) => b.key.compareTo(a.key))
                        : filteredItems.sort((b, a) => b.key.compareTo(a.key));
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

                        return DoneTile(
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
    );
  }
}
