import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:schedule/pages/ai/groq_chat_service.dart';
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
  bool hasGroqApiKey = false;
  List<String> listItemTheme = ['Light Mode', 'Dark Mode', 'System Mode'];
  Color tema(context) {
    Color theme = Theme.of(context).colorScheme.primary;
    return theme;
  }

  int get selectedThemeIndex {
    final index = themeSettingSelected ?? 2;
    if (index < 0 || index >= listItemTheme.length) {
      return 2;
    }
    return index;
  }

  Future<void> _loadSetting() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    setState(() {
      themeSettingSelected = prefs.getInt('theme_Setting') ?? 2;
      dailyReset = prefs.getBool('daily_reset') ?? true;
      addToTopOflist = prefs.getBool('addToTopOflist') ?? true;
      enableSound = prefs.getBool('enable_Sound') ?? true;
      hasGroqApiKey =
          (prefs.getString(groqApiKeyPreferenceKey)?.trim().isNotEmpty) ??
              false;
    });
  }

  Future<void> _saveSetting() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setInt('theme_Setting', selectedThemeIndex);
    await prefs.setBool('daily_reset', dailyReset ?? true);
    await prefs.setBool('addToTopOflist', addToTopOflist ?? true);
    await prefs.setBool('enable_Sound', enableSound ?? true);
  }

  void deleteAll() {
    var box = Hive.box<TodoItem>('todo_item_box');
    showDialog(
      context: context,
      builder: (dialogContext) {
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
                Navigator.of(dialogContext).pop();
              },
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () async {
                final navigator = Navigator.of(dialogContext);
                final messenger = ScaffoldMessenger.of(context);
                SharedPreferences perfs = await SharedPreferences.getInstance();
                await box.clear();
                await resetLevelProgress();
                await perfs.setInt(sumTodoBeDoneKey, 0);
                await perfs.setInt(currentLevelKey, 0);
                await perfs.setInt(nextLevelKey, 1);
                if (!mounted) {
                  return;
                }
                navigator.pop();
                messenger.clearSnackBars();
                messenger.showSnackBar(const SnackBar(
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
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Theme'),
          content: SingleChildScrollView(
            child: SizedBox(
              width: double.minPositive,
              child: StatefulBuilder(
                builder: (context, dialogSetState) {
                  return RadioGroup<int>(
                    groupValue: selectedThemeIndex,
                    onChanged: (value) {
                      dialogSetState(() {
                        themeSettingSelected = value;
                      });
                    },
                    child: ListView.builder(
                      shrinkWrap: true,
                      itemCount: listItemTheme.length,
                      itemBuilder: (context, index) {
                        return RadioListTile<int>(
                          value: index,
                          title: Text(listItemTheme[index]),
                        );
                      },
                    ),
                  );
                },
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () async {
                final selectedTheme = selectedThemeIndex;
                final navigator = Navigator.of(dialogContext);
                var themeProvider =
                    Provider.of<ThemeProvider>(dialogContext, listen: false);
                await themeProvider.setTheme(selectedTheme);
                if (!mounted) {
                  return;
                }
                setState(() {
                  themeSettingSelected = selectedTheme;
                });
                navigator.pop();
              },
              child: const Text('OK'),
            ),
          ],
        );
      },
    );
  }

  Future<void> groqApiKeySetting() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) {
      return;
    }

    final controller = TextEditingController(
      text: prefs.getString(groqApiKeyPreferenceKey) ?? '',
    );

    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Groq API Key'),
          content: TextField(
            controller: controller,
            obscureText: true,
            decoration: const InputDecoration(
              labelText: 'API Key',
              hintText: 'gsk_...',
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () async {
                final navigator = Navigator.of(dialogContext);
                final messenger = ScaffoldMessenger.of(context);
                final apiKey = controller.text.trim();

                if (apiKey.isEmpty) {
                  await prefs.remove(groqApiKeyPreferenceKey);
                } else {
                  await prefs.setString(
                    groqApiKeyPreferenceKey,
                    apiKey,
                  );
                }

                if (!mounted) {
                  return;
                }
                setState(() {
                  hasGroqApiKey = apiKey.isNotEmpty;
                });
                navigator.pop();
                messenger.showSnackBar(
                  SnackBar(
                    content: Text(
                      apiKey.isEmpty
                          ? 'Groq API key cleared'
                          : 'Groq API key saved',
                    ),
                    showCloseIcon: true,
                  ),
                );
              },
              child: const Text('Save'),
            ),
          ],
        );
      },
    ).whenComplete(controller.dispose);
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
                  Text(
                      '${medalLevel[selectedLevel]['medal']} Lvl (${medalLevel[selectedLevel]['level']})'),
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
                      transitionBuilder:
                          (Widget child, Animation<double> animation) {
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
                            style: const TextStyle(
                                color: Colors.black,
                                fontWeight: FontWeight.bold),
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
    super.initState();
    _loadSetting();
  }

  Widget levelTile() {
    return ValueListenableBuilder<Box<dynamic>>(
      valueListenable: Hive.box<dynamic>(levelProgressBoxName).listenable(),
      builder: (context, box, _) {
        final levelProgress = readLevelProgress(box);
        final currentMedal = levelProgress.currentMedal;

        return ListTile(
          isThreeLine: true,
          titleAlignment: ListTileTitleAlignment.center,
          title:
              Text('${currentMedal['medal']} Lvl (${currentMedal['level']})'),
          leading: Image.asset(currentMedal['path'] as String, height: 100),
          subtitle: const Text('Check for Full Detail'),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: SizedBox(
                  width: 100,
                  child: LinearProgressIndicator(
                    minHeight: 10,
                    value: levelProgress.progressValue,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Text(levelProgress.progressText),
            ],
          ),
          onTap: () {
            selectedLevel = levelProgress.currentLevelIndex;
            levelDetail();
          },
        );
      },
    );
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
          levelTile(),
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
                dailyReset = !(dailyReset ?? true);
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
                addToTopOflist = !(addToTopOflist ?? true);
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
                enableSound = !(enableSound ?? true);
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
                ? listItemTheme[2]
                : listItemTheme[selectedThemeIndex],
            onTap: () => themeSetting(),
          ),
          Padding(
            padding: const EdgeInsets.all(15.0),
            child: Text(
              'AI Chatbot',
              style: TextStyle(
                fontSize: 15.0,
                color: tema(context),
              ),
            ),
          ),
          ItemSetting2(
            iconSettings: const Icon(Icons.key_rounded),
            labelSettings: 'Groq API Key',
            information: hasGroqApiKey ? 'Saved' : 'Required for AI chat',
            onTap: groqApiKeySetting,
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
