import 'package:flutter/services.dart';

/// 原生平台通道：直接发送短信和拨打电话（不经过系统界面）
class NativeSOSService {
  static const _channel = MethodChannel('com.tranquil_retirement/sos');

  /// 直接发送短信（后台发送，不打开短信应用）
  static Future<bool> sendSMS(String phoneNumber, String message) async {
    try {
      final result = await _channel.invokeMethod('sendSMS', {
        'phoneNumber': phoneNumber,
        'message': message,
      });
      return result == true;
    } catch (e) {
      return false;
    }
  }

  /// 直接拨打电话（不经过拨号界面）
  static Future<bool> makeCall(String phoneNumber) async {
    try {
      final result = await _channel.invokeMethod('makeCall', {
        'phoneNumber': phoneNumber,
      });
      return result == true;
    } catch (e) {
      return false;
    }
  }
}
