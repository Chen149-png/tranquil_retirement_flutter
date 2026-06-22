import 'package:flutter/foundation.dart';
import '../models/health_record.dart';
import '../services/local_storage_service.dart';
import '../services/supabase_service.dart';

class HealthProvider extends ChangeNotifier {
  List<HealthRecord> _records = [];
  static const _key = 'health_records';

  List<HealthRecord> get records => List.unmodifiable(_records);

  /// 按类型筛选
  List<HealthRecord> recordsByType(HealthDataType type) {
    return _records.where((r) => r.type == type).toList();
  }

  void loadFromLocal() {
    final list = LocalStorageService.loadList(_key);
    _records = list.map((e) {
      // 兼容旧数据（没有 type 字段）
      if (e['type'] == null) {
        return HealthRecord.fromLegacyJson(e, id: e['id']?.toString());
      }
      return HealthRecord.fromJson(e, id: e['id']?.toString());
    }).toList();
    notifyListeners();
    // 后台从 Supabase 同步最新数据
    _syncFromSupabase();
  }

  Future<void> _syncFromSupabase() async {
    try {
      final remote = await SupabaseService.getHealthRecords();
      if (remote.isNotEmpty) {
        _records = remote.map((e) {
          if (e['type'] == null) {
            return HealthRecord.fromLegacyJson(e, id: e['id']?.toString());
          }
          return HealthRecord.fromJson(e, id: e['id']?.toString());
        }).toList();
        await _saveToLocal();
        notifyListeners();
      }
    } catch (e) {
      // 网络异常时使用本地数据
      if (kDebugMode) {
        debugPrint('HealthProvider: 同步健康记录失败 - $e');
      }
    }
  }

  Future<void> addRecord(HealthRecord record) async {
    _records.insert(0, record);
    await _saveToLocal();
    notifyListeners();
    // 后台同步到 Supabase
    SupabaseService.addHealthRecord(record.toJson()).catchError((e) {
      if (kDebugMode) debugPrint('HealthProvider: 健康记录同步失败 - $e');
    });
  }

  Future<void> deleteRecord(int index) async {
    if (index >= 0 && index < _records.length) {
      final record = _records[index];
      _records.removeAt(index);
      await _saveToLocal();
      notifyListeners();
      // 后台同步删除到 Supabase
      if (record.id != null) {
        SupabaseService.deleteHealthRecord(record.id!).catchError((e) {
          if (kDebugMode) debugPrint('HealthProvider: 删除健康记录同步失败 - $e');
        });
      }
    }
  }

  Future<void> _saveToLocal() async {
    await LocalStorageService.saveList(
        _key, _records.map((e) => e.toJson()).toList());
  }
}
