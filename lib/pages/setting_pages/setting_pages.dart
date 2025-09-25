import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:schedule/pages/service/todo_item.dart';
import 'package:schedule/pages/setting_pages/settings_model.dart';
import 'package:schedule/pages/theme/theme_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:provider/provider.dart';

class SettingPages extends StatefulWidget {
  const SettingPages({super.key});

  @override
  State<SettingPages> createState() => _SettingPagesState();
}

class _SettingPagesState extends State<SettingPages> {
  //bool isSwitched1 = false;
  int? themeSettingSelected;
  bool? dailyReset;
  bool? addToTopOflist;
  bool? enableSound;
  List<String> listItemTheme = ['Light Mode', 'Dark Mode'];
  Color tema(context) {
    Color theme = Theme.of(context).colorScheme.primary;
    return theme;
  }

  Future<void> _loadSetting() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    setState(() {
      themeSettingSelected = prefs.getInt('theme_Setting') ?? 1;
      dailyReset = prefs.getBool('daily_reset') ?? true;
      addToTopOflist = prefs.getBool('addToTopOflist') ?? true;
      enableSound = prefs.getBool('enable_Sound') ?? true;
    });
  }

  Future<void> _saveSetting() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setInt('theme_Setting', themeSettingSelected!);
    await prefs.setBool('daily_reset', dailyReset!);
    await prefs.setBool('addToTopOflist', addToTopOflist!);
    await prefs.setBool('enable_Sound', enableSound!);
  }

  void deleteAll() async {
    var box = Hive.box<TodoItem>('todo_item_box');
    SharedPreferences perfs = await SharedPreferences.getInstance();
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Delete All?'),
          content: Text(
            messageToconfirmDelete,
            //style: TextStyle(height: 18),
          ),
          actions: [
            TextButton(
              onPressed: () {
                // Close the dialog without doing anything
                Navigator.of(context).pop();
              },
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                box.clear();
                perfs.setInt('sumTodoBeDone', 0);
                perfs.setInt('currentLevel', 0);
                perfs.setInt('nextLevel', 1);
                Navigator.of(context).pop();
                ScaffoldMessenger.of(context).clearSnackBars();
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                  content: Text('All data deleted successfully'),
                  showCloseIcon: true,
                ));
              },
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );
  }

  void themeSetting() {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Theme'),
          content: SingleChildScrollView(
            child: SizedBox(
              width: double.minPositive,
              child: StatefulBuilder(
                builder: (context, setState) {
                  return ListView.builder(
                    shrinkWrap: true,
                    itemCount: listItemTheme.length,
                    itemBuilder: (context, index) {
                      return RadioListTile(
                        value: index,
                        groupValue: themeSettingSelected,
                        title: Text(listItemTheme[index]),
                        onChanged: (value) {
                          setState(() {
                            themeSettingSelected = value;
                            _saveSetting();
                          });
                        },
                      );
                    },
                  );
                },
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                var themeProvider =
                    Provider.of<ThemeProvider>(context, listen: false);
                if (themeSettingSelected == 0) {
                  themeProvider.setTheme(0);
                  Navigator.pop(context);
                } else {
                  themeProvider.setTheme(1);
                  _saveSetting(); // Pastikan untuk menyimpan perubahan tema ke SharedPreferences
                  Navigator.pop(context);
                }
              },
              child: const Text('OK'),
            ),
          ],
        );
      },
    );
  }

  int selectedLevel = 0;

  void nextMedal() {
    if (selectedLevel < medalLevel.length) {
      selectedLevel++;
    }
  }

  void previousMedal() {
    if (selectedLevel > 0) {
      selectedLevel--;
    }
  }

  void levelDetail() {
  showDialog(
    context: context,
    builder: (context) {
      return StatefulBuilder(
        builder: (context, setState) {
          return AlertDialog(
            title: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('${medalLevel[selectedLevel]['medal']} Lvl (${medalLevel[selectedLevel]['level']})'),
                IconButton(
                  onPressed: () {
                    Navigator.of(context).pop();
                  },
                  icon: const Icon(Icons.close_rounded),
                ),
              ],
            ),
            content: SingleChildScrollView(
              child: Column(
                children: [
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 500),
                    transitionBuilder: (Widget child, Animation<double> animation) {
                      // Menggunakan FadeTransition untuk efek fading
                      return FadeTransition(
                        opacity: animation,
                        child: child,
                      );
                    },
                    child: Row(
                      key: ValueKey<int>(selectedLevel),
                      children: [
                        Image.asset(
                          medalLevel[selectedLevel]['path'],
                          height: 120,
                        ),
                        const SizedBox(width: 20), 
                        Expanded(
                          child: Text(
                            medalLevel[selectedLevel]['info'],
                            style: const TextStyle(color: Colors.black),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text('Complete'),
                      Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(20),
                          color: Colors.amber.shade200,
                          border: Border.all(
                              color: Colors.amber.shade100, width: 5),
                        ),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 4),
                        child: Text(
                          '${medalLevel[selectedLevel]['exp'].toString()}+',
                          style: const TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
                          textAlign: TextAlign.center,
                        ),
                      ),
                      const Text(' tasks to reach the level'),
                    ],
                  ),
                ],
              ),
            ),
            actions: [
              ElevatedButton(
                onPressed: (selectedLevel > 0)
                    ? () {
                        setState(() {
                          selectedLevel--;
                        });
                      }
                    : null,
                child: const Text('Previous'),
              ),
              ElevatedButton(
                onPressed: (selectedLevel < medalLevel.length - 1)
                    ? () {
                        setState(() {
                          selectedLevel++;
                        });
                      }
                    : null,
                child: const Text('Next'),
              ),
            ],
          );
        },
      );
    },
  );
}



  @override
  void initState() {
    _loadSetting();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
      ),
      body: ListView(
        children: [
          Padding(
            padding: const EdgeInsets.all(15.0),
            child: Text(
              'Level',
              style: TextStyle(
                fontSize: 15.0,
                color: tema(context),
              ),
            ),
          ),
          ListTile(
            isThreeLine: true,
            titleAlignment: ListTileTitleAlignment.center,
            title: Text('Newbie'),
            leading: Image.asset('assets/level/Level-1.png', height: 100),
            subtitle: Text('Check for Full Detail'),
            trailing: Row(
              mainAxisSize: MainAxisSize
                  .min, // Membatasi ukuran Row agar sesuai dengan konten
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: Container(
                    width:
                        100, // Menentukan lebar progress bar agar tidak meluas
                    child: LinearProgressIndicator(
                      minHeight: 10,
                      value: 0.55, // Progress bar value
                    ),
                  ),
                ),
                SizedBox(
                    width: 8), // Memberikan jarak antara progress bar dan teks
                Text('55/100'),
              ],
            ),
            onTap: () {
              setState(() {
                levelDetail();
              });
            },
          ),
          Padding(
            padding: const EdgeInsets.all(15.0),
            child: Text(
              'Todo Settings',
              style: TextStyle(
                fontSize: 15.0,
                color: tema(context),
              ),
            ),
          ),
          //Daily reset settings
          ListTile(
            leading: const Icon(Icons.av_timer_rounded),
            subtitle: const Text(
                'Resets completed tasks every 24 hours for daily reuse.'),
            title: const Text('Daily Reset ?'),
            trailing: Switch(
              value: (dailyReset == null) ? true : dailyReset!,
              onChanged: (value) {
                setState(() {
                  dailyReset = value;
                });
                _saveSetting();
              },
            ),
            onTap: () {
              setState(() {
                dailyReset = !dailyReset!;
              });
              _saveSetting();
            },
          ),
          //Setting add to top list
          ListTile(
            leading: const Icon(Icons.add_task_rounded),
            title: const Text('Add to top of list'),
            trailing: Switch(
              value: (addToTopOflist == null) ? true : addToTopOflist!,
              onChanged: (value) {
                setState(() {
                  addToTopOflist = value;
                });
                _saveSetting();
              },
            ),
            onTap: () {
              setState(() {
                addToTopOflist = !addToTopOflist!;
              });
              _saveSetting();
            },
          ),
          ListTile(
            leading: const Icon(Icons.volume_up),
            title: const Text('Enable Sound'),
            trailing: Switch(
              value: (enableSound == null) ? true : enableSound!,
              onChanged: (value) {
                setState(() {
                  enableSound = value;
                });
                _saveSetting();
              },
            ),
            onTap: () {
              setState(() {
                enableSound = !enableSound!;
              });
              _saveSetting();
            },
          ),
          Padding(
            padding: const EdgeInsets.all(15.0),
            child: Text(
              'Theme',
              style: TextStyle(
                fontSize: 15.0,
                color: tema(context),
              ),
            ),
          ),
          ItemSetting2(
            iconSettings: const Icon(Icons.style_outlined),
            labelSettings: 'Theme',
            information: (themeSettingSelected == null)
                ? listItemTheme[0]
                : listItemTheme[themeSettingSelected!],
            onTap: () => themeSetting(),
          ),
          // ItemSetting2(
          //   iconSettings: const Icon(Icons.color_lens_outlined),
          //   labelSettings: 'Theme Color',
          //   onTap: () {},
          // ),
          Padding(
            padding: const EdgeInsets.all(15.0),
            child: Text(
              'About',
              style: TextStyle(
                fontSize: 15.0,
                color: tema(context),
              ),
            ),
          ),
          ItemSetting2(
            iconSettings: const Icon(Icons.help_outline),
            labelSettings: 'Help',
            onTap: () {},
          ),
          ItemSetting2(
            iconSettings: const Icon(Icons.star_border_rounded),
            labelSettings: 'Rate this App',
            onTap: () {},
          ),
          ItemSetting2(
            iconSettings: const Icon(Icons.policy_outlined),
            labelSettings: 'Privacy Policy',
            onTap: () {},
          ),
          ItemSetting2(
            iconSettings: const Icon(Icons.description_outlined),
            labelSettings: 'Licenses',
            onTap: () {},
          ),
          Padding(
            padding: const EdgeInsets.all(15.0),
            child: Text(
              'Delete Data',
              style: TextStyle(
                fontSize: 15.0,
                color: tema(context),
              ),
            ),
          ),
          ItemSetting2(
            iconSettings: const Icon(Icons.delete_forever_outlined),
            labelSettings: 'Delete Data',
            onTap: deleteAll,
          ),
        ],
      ),
    );
  }
}
