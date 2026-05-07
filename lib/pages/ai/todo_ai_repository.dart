import 'package:hive_flutter/hive_flutter.dart';
import 'package:schedule/pages/service/todo_item.dart';
import 'package:schedule/pages/setting_pages/settings_model.dart';
import 'package:schedule/pages/todo_pages/todo_page_model.dart';

class TodoAiRepository {
  static const String boxName = 'todo_item_box';
  static const String luckyBoxName = 'lucky_box';

  Box<TodoItem> get _box => Hive.box<TodoItem>(boxName);
  Box<LuckyBox> get _luckyBox => Hive.box<LuckyBox>(luckyBoxName);
  Box<dynamic> get _levelProgressBox => Hive.box<dynamic>(levelProgressBoxName);

  List<TodoAiSnapshot> snapshots() {
    return _box.toMap().entries.map((entry) {
      final item = entry.value;
      return TodoAiSnapshot(
        id: entry.key as int,
        title: item.title,
        description: item.subtitle,
        notes: item.notes,
        days: item.days,
        done: item.done,
        time: item.time,
      );
    }).toList()
      ..sort((a, b) {
        final timeCompare = (a.time ?? '99:99').compareTo(b.time ?? '99:99');
        if (timeCompare != 0) {
          return timeCompare;
        }
        return a.id.compareTo(b.id);
      });
  }

  String buildContextForAi() {
    return [
      _buildTodoContext(),
      _buildLuckyContext(),
      _buildLevelProgressContext(),
    ].join('\n\n');
  }

  String _buildTodoContext() {
    final items = snapshots();
    if (items.isEmpty) {
      return 'Todo database: empty.';
    }

    return 'Todo database:\n'
        '${items.map((item) => item.toAiContextLine()).join('\n')}';
  }

  String _buildLuckyContext() {
    if (_luckyBox.isEmpty) {
      return 'Lucky box database: empty.';
    }

    final lines = _luckyBox.toMap().entries.map((entry) {
      final item = entry.value;
      final lastReset = item.lastResetTime?.toIso8601String() ?? '-';
      final info = item.infolucky.isEmpty ? '-' : item.infolucky;
      final reward = item.reward.isEmpty ? '-' : item.reward;

      return 'id:${entry.key} | countSpin:${item.countspin} | '
          'lastResetTime:$lastReset | infoLucky:$info | reward:$reward';
    }).join('\n');

    return 'Lucky box database:\n$lines';
  }

  String _buildLevelProgressContext() {
    final progress = readLevelProgress(_levelProgressBox);
    final current = progress.currentMedal;
    final next = progress.nextMedal;
    final nextInfo = progress.isMaxLevel
        ? 'Already at max level.'
        : 'nextLevel:${next['level']} | nextMedal:${next['medal']} | '
            'nextTarget:${next['exp']}';

    return 'Level progress database:\n'
        'completedTasks:${progress.completedTasks} | '
        'currentLevel:${current['level']} | '
        'currentMedal:${current['medal']} | '
        'currentInfo:${current['info']} | '
        'progress:${progress.progressText} | '
        '$nextInfo';
  }

  List<String> localRecommendations() {
    final openItems = snapshots().where((item) => !item.done).toList();
    final recommendations = <String>[];

    if (openItems.isEmpty) {
      recommendations.add('Tidak ada todo aktif.');
    } else {
      final timed = openItems.where((item) => item.hasTime).toList();
      final untimed = openItems.where((item) => !item.hasTime).toList();
      final priority = [...timed, ...untimed].take(5);

      recommendations.addAll(priority.map((item) {
        final time = item.hasTime ? '${item.time} - ' : '';
        return '$time${item.title}';
      }));
    }

    recommendations
      ..add(_luckyRecommendation())
      ..add(_levelProgressRecommendation());

    return recommendations;
  }

  String _luckyRecommendation() {
    if (_luckyBox.isEmpty) {
      return 'Lucky box belum memiliki data spin.';
    }

    final lucky = _luckyBox.getAt(0);
    if (lucky == null) {
      return 'Lucky box belum memiliki data spin.';
    }

    final reward = lucky.reward.isEmpty ? lucky.infolucky : lucky.reward;
    final rewardText = reward.isEmpty ? 'belum ada reward aktif' : reward;

    return 'Lucky box: ${lucky.countspin} spin terpakai, reward: $rewardText.';
  }

  String _levelProgressRecommendation() {
    final progress = readLevelProgress(_levelProgressBox);
    final current = progress.currentMedal;
    if (progress.isMaxLevel) {
      return 'Level progress: ${current['medal']} level ${current['level']} sudah maksimal.';
    }

    final remaining = progress.nextTarget - progress.completedTasks;
    final next = progress.nextMedal;

    return 'Level progress: ${current['medal']} level ${current['level']} '
        '(${progress.progressText}), perlu $remaining todo selesai untuk '
        '${next['medal']} level ${next['level']}.';
  }

  Future<List<String>> applyActions(List<Map<String, dynamic>> actions) async {
    final results = <String>[];

    for (final action in actions) {
      final type = action['type']?.toString().toLowerCase();
      switch (type) {
        case 'create':
          results.add(await _create(action));
          break;
        case 'update':
          results.add(await _update(action));
          break;
        case 'delete':
          results.add(await _delete(action));
          break;
        case 'complete':
          results.add(await _setDone(action, true));
          break;
        case 'reopen':
          results.add(await _setDone(action, false));
          break;
        default:
          results.add('Aksi "$type" tidak dikenali.');
      }
    }

    return results;
  }

  Future<String> _create(Map<String, dynamic> action) async {
    final title = _stringValue(action['title']).trim();
    if (title.isEmpty) {
      return 'Gagal membuat todo: title kosong.';
    }

    final item = TodoItem(
      title,
      _stringValue(action['description']),
      _stringValue(action['notes']),
      action['done'] == true,
      _daysValue(action['days']),
      time: _timeValue(action['time']),
    );

    final key = await _box.add(item);
    return 'Todo dibuat (#$key): $title';
  }

  Future<String> _update(Map<String, dynamic> action) async {
    final id = _intValue(action['id']);
    if (id == null || !_box.containsKey(id)) {
      return 'Gagal update: todo #${action['id']} tidak ditemukan.';
    }

    final old = _box.get(id)!;
    final item = TodoItem(
      _stringValue(action['title'], fallback: old.title),
      _stringValue(action['description'], fallback: old.subtitle),
      _stringValue(action['notes'], fallback: old.notes),
      action['done'] is bool ? action['done'] as bool : old.done,
      action.containsKey('days') ? _daysValue(action['days']) : old.days,
      time: action.containsKey('time') ? _timeValue(action['time']) : old.time,
    );

    await _box.put(id, item);
    return 'Todo diperbarui (#$id): ${item.title}';
  }

  Future<String> _delete(Map<String, dynamic> action) async {
    final id = _intValue(action['id']);
    if (id == null || !_box.containsKey(id)) {
      return 'Gagal hapus: todo #${action['id']} tidak ditemukan.';
    }

    final title = _box.get(id)!.title;
    await _box.delete(id);
    return 'Todo dihapus (#$id): $title';
  }

  Future<String> _setDone(Map<String, dynamic> action, bool done) async {
    final id = _intValue(action['id']);
    if (id == null || !_box.containsKey(id)) {
      return 'Gagal mengubah status: todo #${action['id']} tidak ditemukan.';
    }

    final old = _box.get(id)!;
    await _box.put(
      id,
      TodoItem(
        old.title,
        old.subtitle,
        old.notes,
        done,
        old.days,
        time: old.time,
      ),
    );

    return done
        ? 'Todo ditandai selesai (#$id): ${old.title}'
        : 'Todo dibuka lagi (#$id): ${old.title}';
  }

  String _stringValue(dynamic value, {String fallback = ''}) {
    if (value == null) {
      return fallback;
    }
    return value.toString();
  }

  int? _intValue(dynamic value) {
    if (value is int) {
      return value;
    }
    return int.tryParse(value?.toString() ?? '');
  }

  List<String> _daysValue(dynamic value) {
    if (value is! List) {
      return const [];
    }

    return value
        .map((day) => day.toString())
        .where((day) => days.contains(day))
        .toList();
  }

  String? _timeValue(dynamic value) {
    final raw = value?.toString().trim();
    if (raw == null || raw.isEmpty || raw.toLowerCase() == 'null') {
      return null;
    }

    final match = RegExp(r'^([01]?\d|2[0-3]):([0-5]\d)$').firstMatch(raw);
    if (match == null) {
      return null;
    }

    final hour = match.group(1)!.padLeft(2, '0');
    return '$hour:${match.group(2)}';
  }
}

class TodoAiSnapshot {
  const TodoAiSnapshot({
    required this.id,
    required this.title,
    required this.description,
    required this.notes,
    required this.days,
    required this.done,
    required this.time,
  });

  final int id;
  final String title;
  final String description;
  final String notes;
  final List<String> days;
  final bool done;
  final String? time;

  bool get hasTime => time != null && time!.isNotEmpty;

  String toAiContextLine() {
    final dayText = days.isEmpty ? '-' : days.join(', ');
    final timeText = hasTime ? time : '-';
    final status = done ? 'done' : 'open';

    return 'id:$id | status:$status | time:$timeText | days:$dayText | '
        'title:$title | description:$description | notes:$notes';
  }
}
