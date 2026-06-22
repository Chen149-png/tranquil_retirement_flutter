import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:geolocator/geolocator.dart';

/// 彩云天气返回的实时天气数据
class CaiyunRealtime {
  final double temperature;
  final String skycon;
  final double humidity;
  final double visibility;
  final double windSpeed;
  final int aqi; // 国标 AQI
  final String aqiDescription;

  const CaiyunRealtime({
    required this.temperature,
    required this.skycon,
    required this.humidity,
    required this.visibility,
    required this.windSpeed,
    required this.aqi,
    required this.aqiDescription,
  });

  /// 天气图标描述文本（中文）
  String get skyconText {
    switch (skycon) {
      case 'CLEAR_DAY':
        return '晴';
      case 'CLEAR_NIGHT':
        return '晴';
      case 'PARTLY_CLOUDY_DAY':
        return '多云';
      case 'PARTLY_CLOUDY_NIGHT':
        return '多云';
      case 'CLOUDY':
        return '阴';
      case 'LIGHT_RAIN':
        return '小雨';
      case 'MODERATE_RAIN':
        return '中雨';
      case 'HEAVY_RAIN':
        return '大雨';
      case 'STORM_RAIN':
        return '暴雨';
      case 'LIGHT_SNOW':
        return '小雪';
      case 'MODERATE_SNOW':
        return '中雪';
      case 'HEAVY_SNOW':
        return '大雪';
      case 'FOG':
        return '雾';
      case 'SAND':
        return '沙尘';
      case 'HAZE':
        return '霾';
      case 'WIND':
        return '大风';
      default:
        return skycon;
    }
  }

  /// 空气质量描述
  String get aqiText {
    if (aqi <= 50) return '优';
    if (aqi <= 100) return '良';
    if (aqi <= 150) return '轻度污染';
    if (aqi <= 200) return '中度污染';
    if (aqi <= 300) return '重度污染';
    return '严重污染';
  }

  /// 是否有降雨/降雪等不利天气
  bool get hasPrecipitation =>
      skycon.contains('RAIN') || skycon.contains('SNOW');

  /// 关怀提示文本
  String get careTip {
    if (skycon.contains('RAIN')) return '雨天路滑，减少外出。如需出门，请开启位置守护。';
    if (skycon.contains('SNOW')) return '雪天路滑，注意防滑保暖。';
    if (temperature < 10) return '今日气温较低，注意添加衣物，谨防感冒。';
    if (temperature > 35) return '今日高温，注意防暑降温，多喝水。';
    if (aqi > 150) return '空气质量较差，建议减少户外活动。';
    if (skycon.contains('FOG')) return '大雾天气，出行注意安全。';
    if (skycon.contains('WIND')) return '今日大风，注意防风保暖。';
    return '天气不错，适合适当户外活动。';
  }

  /// 是否需要显示预警标签
  bool get hasWarning =>
      temperature < 10 || temperature > 35 || hasPrecipitation || aqi > 150;

  String get warningLabel {
    if (temperature < 5) return '低温预警';
    if (temperature > 35) return '高温预警';
    if (skycon.contains('HEAVY') || skycon.contains('STORM')) return '暴雨预警';
    if (skycon.contains('SNOW')) return '降雪预警';
    if (aqi > 150) return '污染预警';
    return '天气提醒';
  }
}

/// 彩云天气 API 服务封装
class WeatherService {
  static const _baseUrl = 'https://api.caiyunapp.com/v2.6';
  static const _token = 'LpfERu86APqQgQQm';

  /// 获取当前位置的实时天气
  /// 优先使用 GPS 定位，失败时回退到北京坐标
  static Future<CaiyunRealtime?> getCurrentWeather() async {
    double lat = 39.9042; // 北京（默认回退）
    double lng = 116.4074;

    try {
      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.low,
          timeLimit: Duration(seconds: 5),
        ),
      );
      lat = position.latitude;
      lng = position.longitude;
    } catch (e) {
      if (kDebugMode) debugPrint('WeatherService: 定位失败，使用默认位置 - $e');
    }

    try {
      final url = '$_baseUrl/$_token/${lng.toStringAsFixed(4)},${lat.toStringAsFixed(4)}/realtime.json';
      if (kDebugMode) debugPrint('WeatherService: 请求 $url');

      final response = await http.get(Uri.parse(url)).timeout(
        const Duration(seconds: 10),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(utf8.decode(response.bodyBytes));
        return _parseRealtime(data);
      } else {
        if (kDebugMode) {
          debugPrint('WeatherService: HTTP ${response.statusCode} - ${response.body}');
        }
        return null;
      }
    } catch (e) {
      if (kDebugMode) debugPrint('WeatherService: 获取天气失败 - $e');
      return null;
    }
  }

  static CaiyunRealtime _parseRealtime(Map<String, dynamic> data) {
    final result = data['result'];
    final realtime = result['realtime'];
    final aqi = (result['realtime']['air_quality']?['aqi']?['value'] ?? 0)
        as num;

    return CaiyunRealtime(
      temperature: (realtime['temperature'] as num).toDouble(),
      skycon: realtime['skycon']?.toString() ?? '',
      humidity: (realtime['humidity'] as num?)?.toDouble() ?? 0,
      visibility: (realtime['visibility'] as num?)?.toDouble() ?? 0,
      windSpeed: (realtime['wind']?['speed'] as num?)?.toDouble() ?? 0,
      aqi: aqi.toInt(),
      aqiDescription: _aqiDesc(aqi.toInt()),
    );
  }

  static String _aqiDesc(int aqi) {
    if (aqi <= 50) return '优';
    if (aqi <= 100) return '良';
    if (aqi <= 150) return '轻度污染';
    if (aqi <= 200) return '中度污染';
    if (aqi <= 300) return '重度污染';
    return '严重污染';
  }

  /// 获取逐小时预报
  static Future<CaiyunHourly?> getHourlyForecast() async {
    final pos = await _getPosition();
    try {
      final url = '$_baseUrl/$_token/${pos.lng.toStringAsFixed(4)},${pos.lat.toStringAsFixed(4)}/hourly.json';
      final response = await http.get(Uri.parse(url)).timeout(const Duration(seconds: 10));
      if (response.statusCode == 200) {
        final data = jsonDecode(utf8.decode(response.bodyBytes));
        return _parseHourly(data);
      }
      return null;
    } catch (e) {
      if (kDebugMode) debugPrint('WeatherService: 获取逐小时预报失败 - $e');
      return null;
    }
  }

  /// 获取逐日预报
  static Future<CaiyunDaily?> getDailyForecast() async {
    final pos = await _getPosition();
    try {
      final url = '$_baseUrl/$_token/${pos.lng.toStringAsFixed(4)},${pos.lat.toStringAsFixed(4)}/daily.json';
      final response = await http.get(Uri.parse(url)).timeout(const Duration(seconds: 10));
      if (response.statusCode == 200) {
        final data = jsonDecode(utf8.decode(response.bodyBytes));
        return _parseDaily(data);
      }
      return null;
    } catch (e) {
      if (kDebugMode) debugPrint('WeatherService: 获取逐日预报失败 - $e');
      return null;
    }
  }

  static Future<_Position> _getPosition() async {
    double lat = 39.9042;
    double lng = 116.4074;
    try {
      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.low,
          timeLimit: Duration(seconds: 5),
        ),
      );
      lat = position.latitude;
      lng = position.longitude;
    } catch (_) {}
    return _Position(lat, lng);
  }

  static CaiyunHourly _parseHourly(Map<String, dynamic> data) {
    final result = data['result']?['hourly'];
    if (result == null) return CaiyunHourly(hours: []);
    final tempList = (result['temperature'] as List?)?.cast<Map<String, dynamic>>() ?? [];
    final skyconList = (result['skycon'] as List?)?.cast<Map<String, dynamic>>() ?? [];
    final hours = <HourlyData>[];
    for (int i = 0; i < tempList.length; i++) {
      final t = tempList[i];
      final dateTime = DateTime.parse(t['datetime']?.toString() ?? '');
      final temp = (t['value'] as num?)?.toDouble() ?? 0;
      final skycon = i < skyconList.length ? (skyconList[i]['value']?.toString() ?? '') : '';
      hours.add(HourlyData(dateTime: dateTime, temperature: temp, skycon: skycon));
    }
    return CaiyunHourly(hours: hours);
  }

  static CaiyunDaily _parseDaily(Map<String, dynamic> data) {
    final result = data['result']?['daily'];
    if (result == null) return CaiyunDaily(days: []);
    final tempHighList = (result['temperature'] as List?)?.cast<Map<String, dynamic>>() ?? [];
    // daily temperature 返回的是 [{max, min, avg}, ...] 结构
    final skyconList = (result['skycon'] as List?)?.cast<Map<String, dynamic>>() ?? [];
    final aqiList = (result['air_quality']?['aqi'] as List?)?.cast<Map<String, dynamic>>() ?? [];
    final days = <DailyData>[];
    for (int i = 0; i < tempHighList.length; i++) {
      final t = tempHighList[i];
      final dateTime = DateTime.parse(t['date']?.toString() ?? '');
      final high = (t['max'] as num?)?.toDouble() ?? 0;
      final low = (t['min'] as num?)?.toDouble() ?? 0;
      final skycon = i < skyconList.length ? (skyconList[i]['value']?.toString() ?? '') : '';
      final aqi = i < aqiList.length ? ((aqiList[i]['avg'] as num?)?.toInt() ?? 0) : 0;
      days.add(DailyData(dateTime: dateTime, temperatureHigh: high, temperatureLow: low, skycon: skycon, aqi: aqi));
    }
    return CaiyunDaily(days: days);
  }
}

class _Position {
  final double lat;
  final double lng;
  const _Position(this.lat, this.lng);
}

/// 逐小时预报
class CaiyunHourly {
  final List<HourlyData> hours;
  const CaiyunHourly({required this.hours});
}

class HourlyData {
  final DateTime dateTime;
  final double temperature;
  final String skycon;

  const HourlyData({
    required this.dateTime,
    required this.temperature,
    required this.skycon,
  });

  String get skyconText {
    switch (skycon) {
      case 'CLEAR_DAY': return '晴';
      case 'CLEAR_NIGHT': return '晴';
      case 'PARTLY_CLOUDY_DAY': return '多云';
      case 'PARTLY_CLOUDY_NIGHT': return '多云';
      case 'CLOUDY': return '阴';
      case 'LIGHT_RAIN': return '小雨';
      case 'MODERATE_RAIN': return '中雨';
      case 'HEAVY_RAIN': return '大雨';
      case 'STORM_RAIN': return '暴雨';
      case 'LIGHT_SNOW': return '小雪';
      case 'MODERATE_SNOW': return '中雪';
      case 'HEAVY_SNOW': return '大雪';
      case 'FOG': return '雾';
      case 'SAND': return '沙尘';
      case 'HAZE': return '霾';
      case 'WIND': return '大风';
      default: return skycon;
    }
  }

  bool get hasRain => skycon.contains('RAIN');
}

/// 逐日预报
class CaiyunDaily {
  final List<DailyData> days;
  const CaiyunDaily({required this.days});
}

class DailyData {
  final DateTime dateTime;
  final double temperatureHigh;
  final double temperatureLow;
  final String skycon;
  final int aqi;

  const DailyData({
    required this.dateTime,
    required this.temperatureHigh,
    required this.temperatureLow,
    required this.skycon,
    required this.aqi,
  });

  String get skyconText {
    switch (skycon) {
      case 'CLEAR_DAY': return '晴';
      case 'CLEAR_NIGHT': return '晴';
      case 'PARTLY_CLOUDY_DAY': return '多云';
      case 'PARTLY_CLOUDY_NIGHT': return '多云';
      case 'CLOUDY': return '阴';
      case 'LIGHT_RAIN': return '小雨';
      case 'MODERATE_RAIN': return '中雨';
      case 'HEAVY_RAIN': return '大雨';
      case 'STORM_RAIN': return '暴雨';
      case 'LIGHT_SNOW': return '小雪';
      case 'MODERATE_SNOW': return '中雪';
      case 'HEAVY_SNOW': return '大雪';
      case 'FOG': return '雾';
      case 'SAND': return '沙尘';
      case 'HAZE': return '霾';
      case 'WIND': return '大风';
      default: return skycon;
    }
  }

  String get weekDay {
    const days = ['周日', '周一', '周二', '周三', '周四', '周五', '周六'];
    return days[dateTime.weekday % 7];
  }

  String get dateStr => '${dateTime.month}月${dateTime.day}日';

  bool get hasRain => skycon.contains('RAIN');
}
