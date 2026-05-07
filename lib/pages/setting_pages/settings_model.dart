import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import 'package:shared_preferences/shared_preferences.dart';

//List tile without toggle button
class ItemSetting2 extends StatefulWidget {
  const ItemSetting2(
      {super.key,
      required this.iconSettings,
      required this.labelSettings,
      this.information = '',
      required this.onTap});

  final String labelSettings;
  final Icon iconSettings;
  final String information;
  final VoidCallback onTap;

  @override
  State<ItemSetting2> createState() => _ItemSetting2State();
}

class _ItemSetting2State extends State<ItemSetting2> {
  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: widget.iconSettings,
      subtitle:
          (widget.information.isNotEmpty) ? Text(widget.information) : null,
      title: Text(widget.labelSettings),
      onTap: widget.onTap,
    );
  }
}

String messageToconfirmDelete =
    'Are you sure you want to delete all data?All data will be permanently lost and cannot be recovered.';

const String levelProgressBoxName = 'level_progress_box';
const String sumTodoBeDoneKey = 'sumTodoBeDone';
const String currentLevelKey = 'currentLevel';
const String nextLevelKey = 'nextLevel';

class LevelProgressData {
  const LevelProgressData({
    required this.completedTasks,
    required this.currentLevelIndex,
    required this.nextLevelIndex,
  });

  factory LevelProgressData.fromCompletedTasks(int completedTasks) {
    final safeCompletedTasks = completedTasks < 0 ? 0 : completedTasks;
    var currentIndex = 0;

    for (var index = 0; index < medalLevel.length; index++) {
      final exp = medalLevel[index]['exp'] as int;
      if (safeCompletedTasks >= exp) {
        currentIndex = index;
      } else {
        break;
      }
    }

    final nextIndex =
        currentIndex < medalLevel.length - 1 ? currentIndex + 1 : currentIndex;

    return LevelProgressData(
      completedTasks: safeCompletedTasks,
      currentLevelIndex: currentIndex,
      nextLevelIndex: nextIndex,
    );
  }

  final int completedTasks;
  final int currentLevelIndex;
  final int nextLevelIndex;

  Map<String, dynamic> get currentMedal => medalLevel[currentLevelIndex];
  Map<String, dynamic> get nextMedal => medalLevel[nextLevelIndex];
  bool get isMaxLevel => currentLevelIndex == medalLevel.length - 1;

  int get nextTarget =>
      (isMaxLevel ? currentMedal['exp'] : nextMedal['exp']) as int;

  double get progressValue {
    if (isMaxLevel) {
      return 1;
    }
    if (nextTarget <= 0) {
      return 1;
    }
    return (completedTasks / nextTarget).clamp(0.0, 1.0).toDouble();
  }

  String get progressText {
    final suffix = isMaxLevel ? '+' : '';
    return '$completedTasks/$nextTarget$suffix';
  }
}

class LevelProgressUpdate {
  const LevelProgressUpdate({
    required this.progress,
    required this.reachedNewLevel,
  });

  final LevelProgressData progress;
  final bool reachedNewLevel;
}

Future<Box<dynamic>> openLevelProgressBox() async {
  if (Hive.isBoxOpen(levelProgressBoxName)) {
    return Hive.box<dynamic>(levelProgressBoxName);
  }
  return Hive.openBox<dynamic>(levelProgressBoxName);
}

int _readInt(Box<dynamic> box, String key, {int defaultValue = 0}) {
  final value = box.get(key, defaultValue: defaultValue);
  if (value is int) {
    return value;
  }
  return int.tryParse(value.toString()) ?? defaultValue;
}

LevelProgressData readLevelProgress(Box<dynamic> box) {
  return LevelProgressData.fromCompletedTasks(
    _readInt(box, sumTodoBeDoneKey),
  );
}

Future<void> saveLevelProgress(
  Box<dynamic> box,
  LevelProgressData progress,
) async {
  await box.put(sumTodoBeDoneKey, progress.completedTasks);
  await box.put(currentLevelKey, progress.currentLevelIndex);
  await box.put(nextLevelKey, progress.nextLevelIndex);
}

Future<void> migrateLevelProgressFromPreferences({
  int fallbackCompletedTasks = 0,
}) async {
  final box = await openLevelProgressBox();
  if (box.containsKey(sumTodoBeDoneKey)) {
    await saveLevelProgress(box, readLevelProgress(box));
    return;
  }

  final prefs = await SharedPreferences.getInstance();
  final completedTasks =
      prefs.getInt(sumTodoBeDoneKey) ?? fallbackCompletedTasks;

  await saveLevelProgress(
    box,
    LevelProgressData.fromCompletedTasks(completedTasks),
  );
}

Future<LevelProgressUpdate> addCompletedTodoProgress() async {
  final box = await openLevelProgressBox();
  final oldProgress = readLevelProgress(box);
  final newProgress = LevelProgressData.fromCompletedTasks(
    oldProgress.completedTasks + 1,
  );

  await saveLevelProgress(box, newProgress);

  return LevelProgressUpdate(
    progress: newProgress,
    reachedNewLevel:
        newProgress.currentLevelIndex > oldProgress.currentLevelIndex,
  );
}

Future<void> resetLevelProgress() async {
  final box = await openLevelProgressBox();
  await saveLevelProgress(
    box,
    LevelProgressData.fromCompletedTasks(0),
  );
}

final List<Map<String, dynamic>> medalLevel = [
  {
    'level': 1,
    'path': 'assets/level/Level-1.png',
    'medal': 'Newbie',
    'info': 'A beginner taking their first steps.',
    'exp': 0, // Mulai dari 0 untuk level pertama
  },
  {
    'level': 2,
    'path': 'assets/level/Level-2.png',
    'medal': 'Progressive',
    'info': 'Starting to show consistent progress.',
    'exp': 2, // Harus menyelesaikan 5 to-do untuk naik ke level ini
  },
  {
    'level': 3,
    'path': 'assets/level/Level-3.png',
    'medal': 'Developer',
    'info': 'Building skills and expanding horizons.',
    'exp': 4, // Total to-do untuk mencapai level ini
  },
  {
    'level': 4,
    'path': 'assets/level/Level-4.png',
    'medal': 'Expert',
    'info': 'Demonstrating advanced knowledge and ability.',
    'exp': 8, // Total to-do untuk mencapai level ini
  },
  {
    'level': 5,
    'path': 'assets/level/Level-5.png',
    'medal': 'Master',
    'info': 'Achieving mastery through dedication and hard work.',
    'exp': 10, // Total to-do untuk mencapai level ini
  },
  {
    'level': 6,
    'path': 'assets/level/Level-6.png',
    'medal': 'Grandmaster',
    'info': 'Reaching elite status with exceptional expertise.',
    'exp': 12, // Total to-do untuk mencapai level ini
  },
  {
    'level': 7,
    'path': 'assets/level/Level-7.png',
    'medal': 'Legend',
    'info': 'Becoming a symbol of greatness and inspiration.',
    'exp': 14, // Total to-do untuk mencapai level ini
  },
  {
    'level': 8,
    'path': 'assets/level/Level-8.png',
    'medal': 'Mythic',
    'info': 'Transcending the ordinary with mythical achievements.',
    'exp': 16, // Total to-do untuk mencapai level ini
  },
  {
    'level': 9,
    'path': 'assets/level/Level-9.png',
    'medal': 'Immortal',
    'info': 'Leaving a lasting legacy that stands the test of time.',
    'exp': 18, // Total to-do untuk mencapai level ini
  },
  {
    'level': 10,
    'path': 'assets/level/Level-10.png',
    'medal': 'Eternal',
    'info': 'Achieving the ultimate level of timeless greatness.',
    'exp': 20, // Total to-do untuk mencapai level ini
  },
];
