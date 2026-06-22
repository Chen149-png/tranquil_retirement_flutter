import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../services/local_storage_service.dart';
import '../services/supabase_service.dart';

/// 认证状态管理（邮箱 OTP 登录）
class AuthProvider extends ChangeNotifier {
  User? _user;
  bool _isLoading = false;
  String? _error;

  User? get user => _user;
  bool get isLoggedIn => _user != null;
  bool get isLoading => _isLoading;
  String? get error => _error;
  String get userId => _user?.id ?? '';
  String get userEmail => _user?.email ?? '';

  /// 初始化时检查是否已登录
  void checkSession() {
    final currentUser = SupabaseService.client.auth.currentUser;
    if (currentUser != null) {
      _user = currentUser;
    }
    notifyListeners();
  }

  /// 发送邮箱验证码
  Future<bool> sendOtp(String email) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await SupabaseService.client.auth.signInWithOtp(
        email: email,
        shouldCreateUser: true,
      );
      _isLoading = false;
      notifyListeners();
      return true;
    } on AuthException catch (e) {
      _error = _mapAuthError(e.message);
      _isLoading = false;
      notifyListeners();
      return false;
    } catch (e) {
      _error = '发送验证码失败，请稍后重试';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  /// 验证邮箱验证码并登录
  Future<bool> verifyOtp(String email, String token) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await SupabaseService.client.auth.verifyOTP(
        email: email,
        token: token,
        type: OtpType.magiclink,
      );
      _user = SupabaseService.client.auth.currentUser;
      await LocalStorageService.setLoggedIn(true);
      await LocalStorageService.setEmail(email);
      _isLoading = false;
      notifyListeners();
      return true;
    } on AuthException catch (e) {
      _error = _mapAuthError(e.message);
      _isLoading = false;
      notifyListeners();
      return false;
    } catch (e) {
      _error = '验证失败，请检查验证码是否正确';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  /// 退出登录
  Future<void> signOut() async {
    try {
      await SupabaseService.client.auth.signOut();
    } catch (_) {
      // 即使服务端退出失败，也清除本地状态
    }
    _user = null;
    _error = null;
    await LocalStorageService.setLoggedIn(false);
    await LocalStorageService.setEmail('');
    notifyListeners();
  }

  /// 清除错误信息
  void clearError() {
    _error = null;
    notifyListeners();
  }

  /// 将 Supabase 错误信息映射为用户友好的中文提示
  String _mapAuthError(String message) {
    if (message.contains('rate limit') || message.contains('too many')) {
      return '操作过于频繁，请稍后再试';
    }
    if (message.contains('invalid')) {
      return '验证码错误，请重新输入';
    }
    if (message.contains('expired')) {
      return '验证码已过期，请重新获取';
    }
    if (message.contains('not found') || message.contains('user not found')) {
      return '用户不存在';
    }
    return '认证失败，请稍后重试';
  }
}
