import 'package:flutter/foundation.dart';
import '../models/emergency_contact.dart';
import '../services/local_storage_service.dart';
import '../services/supabase_service.dart';

class EmergencyProvider extends ChangeNotifier {
  List<EmergencyContact> _contacts = [];
  static const _key = 'emergency_contacts';

  List<EmergencyContact> get contacts => List.unmodifiable(_contacts);
  EmergencyContact? get primaryContact {
    try {
      return _contacts.firstWhere((c) => c.isPrimary);
    } catch (_) {
      return _contacts.isNotEmpty ? _contacts.first : null;
    }
  }

  void loadFromLocal() {
    final list = LocalStorageService.loadList(_key);
    _contacts = list
        .map((e) => EmergencyContact.fromJson(e, id: e['id']?.toString()))
        .toList();
    notifyListeners();
    // 后台从 Supabase 同步最新数据
    _syncFromSupabase();
  }

  Future<void> _syncFromSupabase() async {
    try {
      final remote = await SupabaseService.getEmergencyContacts();
      if (remote.isNotEmpty) {
        _contacts = remote
            .map((e) =>
                EmergencyContact.fromJson(e, id: e['id']?.toString()))
            .toList();
        await _saveToLocal();
        notifyListeners();
      }
    } catch (e) {
      // 网络异常时使用本地数据
      if (kDebugMode) {
        debugPrint('EmergencyProvider: 同步紧急联系人失败 - $e');
      }
    }
  }

  Future<void> addContact(EmergencyContact contact) async {
    // 如果设置为主联系人，先取消其他的
    if (contact.isPrimary) {
      for (int i = 0; i < _contacts.length; i++) {
        if (_contacts[i].isPrimary) {
          _contacts[i] = _contacts[i].copyWith(isPrimary: false);
        }
      }
    }
    // 检查是否已存在（按电话）
    final idx = _contacts.indexWhere((c) => c.phoneNumber == contact.phoneNumber);
    if (idx >= 0) {
      _contacts[idx] = contact;
    } else {
      _contacts.add(contact);
    }
    await _saveToLocal();
    notifyListeners();
    // 后台同步到 Supabase
    SupabaseService.saveEmergencyContact(contact.toJson()).catchError((e) {
      if (kDebugMode) debugPrint('EmergencyProvider: 联系人同步失败 - $e');
    });
  }

  /// 设置主联系人
  Future<void> setPrimary(int index) async {
    if (index < 0 || index >= _contacts.length) return;
    for (int i = 0; i < _contacts.length; i++) {
      _contacts[i] = _contacts[i].copyWith(isPrimary: i == index);
    }
    await _saveToLocal();
    notifyListeners();
  }

  Future<void> deleteContact(int index) async {
    if (index >= 0 && index < _contacts.length) {
      final contact = _contacts[index];
      _contacts.removeAt(index);
      await _saveToLocal();
      notifyListeners();
      // 后台同步删除到 Supabase
      if (contact.id != null) {
        SupabaseService.deleteEmergencyContact(contact.id!).catchError((e) {
          if (kDebugMode) debugPrint('EmergencyProvider: 删除联系人同步失败 - $e');
        });
      }
    }
  }

  Future<void> _saveToLocal() async {
    await LocalStorageService.saveList(
        _key, _contacts.map((e) => e.toJson()).toList());
  }
}
