import 'package:flutter/foundation.dart';
import '../models/medicine_reminder.dart';
import '../models/medicine_intake_record.dart';
import '../services/local_storage_service.dart';
import '../services/supabase_service.dart';
import '../services/notification_service.dart';

class MedicineProvider extends ChangeNotifier {
  List<MedicineReminder> _reminders = [];
  List<MedicineIntakeRecord> _intakeRecords = [];
  static const _remindersKey = 'medicine_reminders';
  static const _intakeKey = 'medicine_intake_records';

  List<MedicineReminder> get reminders => List.unmodifiable(_reminders);
  List<MedicineIntakeRecord> get intakeRecords =>
      List.unmodifiable(_intakeRecords);

  /// 获取今日的服药记录
  List<MedicineIntakeRecord> get todayRecords {
    final now = DateTime.now();
    final todayStart = DateTime(now.year, now.month, now.day);
    final todayEnd = todayStart.add(const Duration(days: 1));
    return _intakeRecords
        .where((r) =>
            r.scheduledTime.isAfter(todayStart) &&
            r.scheduledTime.isBefore(todayEnd))
        .toList();
  }

  /// 获取今日已服用数量
  int get todayTakenCount =>
      todayRecords.where((r) => r.status == IntakeStatus.taken).length;

  /// 获取今日总计划数量
  int get todayTotalCount =>
      _reminders.where((r) => r.isEnabled).length;

  /// 获取今日完成率
  double get todayCompletionRate {
    if (todayTotalCount == 0) return 0;
    return todayTakenCount / todayTotalCount;
  }

  /// 获取本周服药统计
  WeeklyStats get weeklyStats {
    final now = DateTime.now();
    final weekStart = now.subtract(Duration(days: now.weekday - 1));
    final weekStartDay =
        DateTime(weekStart.year, weekStart.month, weekStart.day);

    int totalPlanned = 0;
    int totalTaken = 0;
    int totalSkipped = 0;

    // 每天的统计
    final dailyStats = <String, DayStat>{};

    for (int i = 0; i < 7; i++) {
      final day = weekStartDay.add(Duration(days: i));
      final dayEnd = day.add(const Duration(days: 1));
      final dayKey =
          '${day.month}/${day.day}';

      final dayRecords = _intakeRecords.where((r) =>
          r.scheduledTime.isAfter(day) && r.scheduledTime.isBefore(dayEnd));

      final taken =
          dayRecords.where((r) => r.status == IntakeStatus.taken).length;
      final skipped =
          dayRecords.where((r) => r.status == IntakeStatus.skipped).length;

      // 计划数 = 启用的提醒数
      final planned = _reminders.where((r) => r.isEnabled).length;

      dailyStats[dayKey] = DayStat(
        date: day,
        planned: planned,
        taken: taken,
        skipped: skipped,
      );

      totalPlanned += planned;
      totalTaken += taken;
      totalSkipped += skipped;
    }

    return WeeklyStats(
      totalPlanned: totalPlanned,
      totalTaken: totalTaken,
      totalSkipped: totalSkipped,
      dailyStats: dailyStats,
    );
  }

  /// 检测漏服（今天的提醒中，时间已过但未服用的）
  List<MedicineReminder> get missedToday {
    final now = DateTime.now();
    final todayStart = DateTime(now.year, now.month, now.day);

    return _reminders.where((r) {
      if (!r.isEnabled) return false;
      // 检查是否已过提醒时间
      final reminderTime = DateTime(
        now.year,
        now.month,
        now.day,
        r.hour,
        r.minute,
      );
      if (reminderTime.isAfter(now)) return false; // 还没到时间

      // 检查今天是否已服用
      final taken = _intakeRecords.any((record) =>
          record.medicineName == r.medicineName &&
          record.scheduledTime.isAfter(todayStart) &&
          record.status == IntakeStatus.taken);
      return !taken;
    }).toList();
  }

  void loadFromLocal() {
    final remindersList = LocalStorageService.loadList(_remindersKey);
    _reminders = remindersList
        .map((e) => MedicineReminder.fromJson(e, id: e['id']?.toString()))
        .toList();

    final recordsList = LocalStorageService.loadList(_intakeKey);
    _intakeRecords = recordsList
        .map((e) => MedicineIntakeRecord.fromJson(e, id: e['id']?.toString()))
        .toList();

    notifyListeners();
    _syncFromSupabase();
    _scheduleAllNotifications();
    _checkMissedDoses();
  }

  Future<void> _syncFromSupabase() async {
    try {
      final remote = await SupabaseService.getMedicineReminders();
      if (remote.isNotEmpty) {
        _reminders = remote
            .map((e) => MedicineReminder.fromJson(e, id: e['id']?.toString()))
            .toList();
        await _saveToLocal();
        notifyListeners();
        _scheduleAllNotifications();
      }
    } catch (e) {
      if (kDebugMode) {
        debugPrint('MedicineProvider: 同步用药提醒失败 - $e');
      }
    }
  }

  /// 检查并发送漏服提醒
  void _checkMissedDoses() {
    final missed = missedToday;
    for (final reminder in missed) {
      NotificationService().showMissedReminder(reminder.medicineName);
    }
  }

  /// 调度所有提醒的通知
  Future<void> _scheduleAllNotifications() async {
    for (final reminder in _reminders) {
      await NotificationService().scheduleReminder(reminder);
    }
  }

  Future<void> addReminder(MedicineReminder reminder) async {
    _reminders.add(reminder);
    await _saveToLocal();
    notifyListeners();
    await NotificationService().scheduleReminder(reminder);
    SupabaseService.addMedicineReminder(reminder.toJson()).catchError((e) {
      if (kDebugMode) debugPrint('MedicineProvider: 添加提醒同步失败 - $e');
    });
  }

  /// 编辑提醒
  Future<void> updateReminder(int index, MedicineReminder updated) async {
    if (index >= 0 && index < _reminders.length) {
      final old = _reminders[index];
      _reminders[index] = updated;
      await _saveToLocal();
      notifyListeners();
      // 更新通知
      await NotificationService().cancelReminder(old);
      await NotificationService().scheduleReminder(updated);
      // 同步到 Supabase
      if (updated.id != null) {
        SupabaseService.updateMedicineReminder(
                updated.id!, updated.toJson())
            .catchError((e) {
          if (kDebugMode) debugPrint('MedicineProvider: 更新提醒同步失败 - $e');
        });
      }
    }
  }

  Future<void> toggleReminder(int index) async {
    if (index >= 0 && index < _reminders.length) {
      final reminder = _reminders[index];
      final updated = reminder.copyWith(isEnabled: !reminder.isEnabled);
      _reminders[index] = updated;
      await _saveToLocal();
      notifyListeners();
      await NotificationService().scheduleReminder(updated);
      if (updated.id != null) {
        SupabaseService.updateMedicineReminder(
                updated.id!, {'is_enabled': updated.isEnabled})
            .catchError((e) {
          if (kDebugMode) debugPrint('MedicineProvider: 更新提醒同步失败 - $e');
        });
      }
    }
  }

  Future<void> deleteReminder(int index) async {
    if (index >= 0 && index < _reminders.length) {
      final reminder = _reminders[index];
      _reminders.removeAt(index);
      await _saveToLocal();
      notifyListeners();
      await NotificationService().cancelReminder(reminder);
      if (reminder.id != null) {
        SupabaseService.deleteMedicineReminder(reminder.id!).catchError((e) {
          if (kDebugMode) debugPrint('MedicineProvider: 删除提醒同步失败 - $e');
        });
      }
    }
  }

  /// 记录服药
  Future<void> recordIntake(MedicineIntakeRecord record) async {
    _intakeRecords.insert(0, record);
    await _saveIntakeRecords();
    notifyListeners();
    SupabaseService.addIntakeRecord(record.toJson()).catchError((e) {
      if (kDebugMode) debugPrint('MedicineProvider: 服药记录同步失败 - $e');
    });
  }

  /// 标记为已服用
  Future<void> markAsTaken(MedicineReminder reminder) async {
    final record = MedicineIntakeRecord(
      medicineName: reminder.medicineName,
      scheduledTime: DateTime(
        DateTime.now().year,
        DateTime.now().month,
        DateTime.now().day,
        reminder.hour,
        reminder.minute,
      ),
      intakeTime: DateTime.now(),
      status: IntakeStatus.taken,
      dosage: reminder.dosage,
    );
    await recordIntake(record);
  }

  /// 标记为跳过
  Future<void> markAsSkipped(MedicineReminder reminder,
      {String? reason}) async {
    final record = MedicineIntakeRecord(
      medicineName: reminder.medicineName,
      scheduledTime: DateTime(
        DateTime.now().year,
        DateTime.now().month,
        DateTime.now().day,
        reminder.hour,
        reminder.minute,
      ),
      status: IntakeStatus.skipped,
      note: reason,
      dosage: reminder.dosage,
    );
    await recordIntake(record);
  }

  /// 检查某药品今日是否已服用
  bool isTakenToday(MedicineReminder reminder) {
    final now = DateTime.now();
    final todayStart = DateTime(now.year, now.month, now.day);
    return _intakeRecords.any((r) =>
        r.medicineName == reminder.medicineName &&
        r.scheduledTime.isAfter(todayStart) &&
        r.status == IntakeStatus.taken);
  }

  /// 获取某药品今日记录
  MedicineIntakeRecord? getTodayRecord(MedicineReminder reminder) {
    final now = DateTime.now();
    final todayStart = DateTime(now.year, now.month, now.day);
    try {
      return _intakeRecords.firstWhere((r) =>
          r.medicineName == reminder.medicineName &&
          r.scheduledTime.isAfter(todayStart));
    } catch (_) {
      return null;
    }
  }

  /// 获取最近 N 天的服药记录
  List<MedicineIntakeRecord> getRecentRecords(int days) {
    final cutoff = DateTime.now().subtract(Duration(days: days));
    return _intakeRecords
        .where((r) => r.scheduledTime.isAfter(cutoff))
        .toList();
  }

  /// 获取某药品历史记录
  List<MedicineIntakeRecord> getRecordsForMedicine(String medicineName) {
    return _intakeRecords
        .where((r) => r.medicineName == medicineName)
        .toList();
  }

  Future<void> _saveToLocal() async {
    await LocalStorageService.saveList(
        _remindersKey, _reminders.map((e) => e.toJson()).toList());
  }

  Future<void> _saveIntakeRecords() async {
    await LocalStorageService.saveList(
        _intakeKey, _intakeRecords.map((e) => e.toJson()).toList());
  }
}

/// 每周统计
class WeeklyStats {
  final int totalPlanned;
  final int totalTaken;
  final int totalSkipped;
  final Map<String, DayStat> dailyStats;

  WeeklyStats({
    required this.totalPlanned,
    required this.totalTaken,
    required this.totalSkipped,
    required this.dailyStats,
  });

  double get completionRate =>
      totalPlanned > 0 ? totalTaken / totalPlanned : 0;
  int get totalMissed => totalPlanned - totalTaken - totalSkipped;
}

/// 每日统计
class DayStat {
  final DateTime date;
  final int planned;
  final int taken;
  final int skipped;

  DayStat({
    required this.date,
    required this.planned,
    required this.taken,
    required this.skipped,
  });

  double get rate => planned > 0 ? taken / planned : 0;
}
