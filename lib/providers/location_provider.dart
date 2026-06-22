import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';
import '../models/home_location.dart';
import '../services/local_storage_service.dart';
import '../services/supabase_service.dart';
import '../services/notification_service.dart';

/// 围栏事件类型
enum GeofenceEventType { entered, exited }

/// 围栏事件
class GeofenceEvent {
  final GeofenceEventType type;
  final double distance; // 距家距离（米）
  final DateTime timestamp;
  final Position position;

  GeofenceEvent({
    required this.type,
    required this.distance,
    required this.timestamp,
    required this.position,
  });
}

class LocationProvider extends ChangeNotifier {
  HomeLocation? _homeLocation;
  bool _guardEnabled = false;
  bool _isMonitoring = false;
  Position? _currentPosition;
  double? _currentDistance; // 距家距离（米）
  bool _isInsideGeofence = true;
  DateTime? _lastCheckTime;
  StreamSubscription<Position>? _positionSubscription;
  Timer? _periodicCheckTimer;

  // 事件流（供 UI 监听围栏事件）
  final _eventController = StreamController<GeofenceEvent>.broadcast();
  Stream<GeofenceEvent> get geofenceEvents => _eventController.stream;

  static const _key = 'home_location';

  HomeLocation? get homeLocation => _homeLocation;
  bool get guardEnabled => _guardEnabled;
  bool get isMonitoring => _isMonitoring;
  Position? get currentPosition => _currentPosition;
  double? get currentDistance => _currentDistance;
  bool get isInsideGeofence => _isInsideGeofence;
  DateTime? get lastCheckTime => _lastCheckTime;
  String get homeAddress => _homeLocation?.address ?? '未设置';
  bool get hasHomeLocation => _homeLocation != null;
  int get guardRadius => _homeLocation?.radius ?? 500;

  void loadFromLocal() {
    final data = LocalStorageService.loadMap(_key);
    if (data != null) {
      _homeLocation = HomeLocation.fromJson(data);
    }
    _guardEnabled = LocalStorageService.locationGuardEnabled;
    notifyListeners();
    _syncFromSupabase();

    // 如果围栏已启用且有家庭地址，自动开始监控
    if (_guardEnabled && _homeLocation != null) {
      startMonitoring();
    }
  }

  Future<void> _syncFromSupabase() async {
    try {
      final remote = await SupabaseService.getHomeLocation();
      if (remote != null) {
        _homeLocation = HomeLocation.fromJson(remote);
        await LocalStorageService.saveMap(_key, remote);
        notifyListeners();
      }
    } catch (e) {
      if (kDebugMode) {
        debugPrint('LocationProvider: 同步家庭地址失败 - $e');
      }
    }
  }

  Future<void> setHomeLocation(HomeLocation location) async {
    _homeLocation = location;
    await LocalStorageService.saveMap(_key, location.toJson());
    notifyListeners();
    SupabaseService.saveHomeLocation(location.toJson()).catchError((e) {
      if (kDebugMode) debugPrint('LocationProvider: 家庭地址同步失败 - $e');
    });
  }

  /// 更新围栏半径
  Future<void> updateRadius(int newRadius) async {
    if (_homeLocation != null) {
      _homeLocation = _homeLocation!.copyWith(radius: newRadius);
      await LocalStorageService.saveMap(_key, _homeLocation!.toJson());
      notifyListeners();
    }
  }

  Future<void> toggleGuard(bool value) async {
    _guardEnabled = value;
    LocalStorageService.locationGuardEnabled = value;
    if (value && _homeLocation != null) {
      startMonitoring();
    } else {
      stopMonitoring();
    }
    notifyListeners();
  }

  /// 开始后台位置监控
  void startMonitoring() {
    if (_isMonitoring || _homeLocation == null) return;
    _isMonitoring = true;

    // 使用位置流持续监控（高精度，每 30 秒或 50 米更新一次）
    const locationSettings = LocationSettings(
      accuracy: LocationAccuracy.high,
      distanceFilter: 50, // 至少移动 50 米才触发更新
    );

    _positionSubscription = Geolocator.getPositionStream(
      locationSettings: locationSettings,
    ).listen(
      _onPositionUpdate,
      onError: (e) {
        if (kDebugMode) debugPrint('LocationProvider: 位置流错误 - $e');
      },
    );

    // 每 60 秒也做一次主动检查（兜底）
    _periodicCheckTimer = Timer.periodic(
      const Duration(seconds: 60),
      (_) => _periodicLocationCheck(),
    );

    if (kDebugMode) debugPrint('LocationProvider: 后台监控已启动');
    notifyListeners();
  }

  /// 停止后台监控
  void stopMonitoring() {
    _isMonitoring = false;
    _positionSubscription?.cancel();
    _positionSubscription = null;
    _periodicCheckTimer?.cancel();
    _periodicCheckTimer = null;
    if (kDebugMode) debugPrint('LocationProvider: 后台监控已停止');
    notifyListeners();
  }

  /// 位置流更新回调
  void _onPositionUpdate(Position position) {
    _currentPosition = position;
    _lastCheckTime = DateTime.now();

    if (_homeLocation != null) {
      _currentDistance = Geolocator.distanceBetween(
        position.latitude,
        position.longitude,
        _homeLocation!.latitude,
        _homeLocation!.longitude,
      );

      final wasInside = _isInsideGeofence;
      _isInsideGeofence = _currentDistance! <= _homeLocation!.radius;

      // 检测围栏事件
      if (wasInside && !_isInsideGeofence) {
        _onGeofenceExit(position);
      } else if (!wasInside && _isInsideGeofence) {
        _onGeofenceEnter(position);
      }
    }

    notifyListeners();
  }

  /// 兜底定期检查
  Future<void> _periodicLocationCheck() async {
    try {
      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.medium,
          timeLimit: Duration(seconds: 10),
        ),
      );
      _onPositionUpdate(position);
    } catch (e) {
      if (kDebugMode) debugPrint('LocationProvider: 定期检查失败 - $e');
    }
  }

  /// 离开围栏
  void _onGeofenceExit(Position position) {
    if (kDebugMode) debugPrint('LocationProvider: 离开安全区域');
    _eventController.add(GeofenceEvent(
      type: GeofenceEventType.exited,
      distance: _currentDistance!,
      timestamp: DateTime.now(),
      position: position,
    ));
    // 发送通知
    NotificationService().showGeofenceAlert(
      '位置守护提醒',
      '您已离开安全区域（距家 ${_currentDistance!.toStringAsFixed(0)} 米），请注意安全。',
    );
  }

  /// 进入围栏
  void _onGeofenceEnter(Position position) {
    if (kDebugMode) debugPrint('LocationProvider: 回到安全区域');
    _eventController.add(GeofenceEvent(
      type: GeofenceEventType.entered,
      distance: _currentDistance!,
      timestamp: DateTime.now(),
      position: position,
    ));
    NotificationService().showGeofenceAlert(
      '位置守护提醒',
      '您已回到安全区域，欢迎回家！',
    );
  }

  /// 手动获取当前位置并检查围栏
  Future<Position?> fetchCurrentLocation() async {
    try {
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        return null;
      }

      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 15),
        ),
      );

      _onPositionUpdate(position);
      return position;
    } catch (e) {
      if (kDebugMode) debugPrint('LocationProvider: 获取位置失败 - $e');
      return null;
    }
  }

  @override
  void dispose() {
    stopMonitoring();
    _eventController.close();
    super.dispose();
  }
}
