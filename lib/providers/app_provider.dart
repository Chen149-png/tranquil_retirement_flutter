import 'package:flutter/foundation.dart';
import '../services/local_storage_service.dart';
import '../services/supabase_service.dart';

/// 全局应用状态：角色切换、用户信息
class AppProvider extends ChangeNotifier {
  String _userRole = 'elder';
  String _userName = '';
  String? _bindingCode;

  String get userRole => _userRole;
  String get userName => _userName;
  String? get bindingCode => _bindingCode;
  bool get isElder => _userRole == 'elder';
  bool get isChild => _userRole == 'child';

  void loadFromPrefs() {
    _userRole = LocalStorageService.userRole;
    _userName = LocalStorageService.userName;
    _bindingCode = LocalStorageService.bindingCode;
    notifyListeners();
  }

  void switchRole(String role) {
    _userRole = role;
    LocalStorageService.userRole = role;
    notifyListeners();
  }

  void setUserName(String name) {
    _userName = name;
    LocalStorageService.userName = name;
    notifyListeners();
  }

  void setBindingCode(String? code) {
    _bindingCode = code;
    LocalStorageService.bindingCode = code;
    notifyListeners();
    // 后台同步到 Supabase：长辈创建绑定码
    if (code != null && isElder) {
      SupabaseService.createBindingCode({
        'binding_code': code,
        'elder_name': _userName.isNotEmpty ? _userName : '长辈',
        'is_bound': false,
      }).catchError((e) {
        if (kDebugMode) debugPrint('AppProvider: 创建绑定码同步失败 - $e');
      });
    }
    // 子女输入绑定码完成绑定
    if (code != null && isChild) {
      SupabaseService.confirmBinding(
        code,
        _userName.isNotEmpty ? _userName : '子女',
      ).catchError((e) {
        if (kDebugMode) debugPrint('AppProvider: 确认绑定同步失败 - $e');
      });
    }
  }
}
