enum HealthDataType {
  bloodPressure,
  heartRate,
  bloodGlucose,
  weight,
}

class HealthRecord {
  final String? id;
  final HealthDataType type;

  // 血压
  final int? systolic; // 收缩压
  final int? diastolic; // 舒张压

  // 心率
  final int? heartRate;

  // 血糖
  final double? bloodGlucose;
  final bool isFasting; // 餐前/餐后

  // 体重
  final double? weight;

  // 通用
  final String? note;
  final DateTime timestamp;

  HealthRecord({
    this.id,
    required this.type,
    this.systolic,
    this.diastolic,
    this.heartRate,
    this.bloodGlucose,
    this.isFasting = true,
    this.weight,
    this.note,
    required this.timestamp,
  });

  /// 血压的显示字符串 "120/80"
  String get bloodPressureText {
    if (systolic != null && diastolic != null) {
      return '$systolic/$diastolic';
    }
    return '';
  }

  /// 类型显示名
  String get typeLabel {
    switch (type) {
      case HealthDataType.bloodPressure:
        return '血压';
      case HealthDataType.heartRate:
        return '心率';
      case HealthDataType.bloodGlucose:
        return '血糖';
      case HealthDataType.weight:
        return '体重';
    }
  }

  /// 数值显示字符串
  String get valueText {
    switch (type) {
      case HealthDataType.bloodPressure:
        return bloodPressureText;
      case HealthDataType.heartRate:
        return '$heartRate';
      case HealthDataType.bloodGlucose:
        return bloodGlucose?.toStringAsFixed(1) ?? '';
      case HealthDataType.weight:
        return weight?.toStringAsFixed(1) ?? '';
    }
  }

  /// 单位
  String get unit {
    switch (type) {
      case HealthDataType.bloodPressure:
        return 'mmHg';
      case HealthDataType.heartRate:
        return 'bpm';
      case HealthDataType.bloodGlucose:
        return 'mmol/L';
      case HealthDataType.weight:
        return 'kg';
    }
  }

  /// 是否正常
  bool get isNormal {
    switch (type) {
      case HealthDataType.bloodPressure:
        return systolic != null &&
            diastolic != null &&
            systolic! >= 90 &&
            systolic! <= 140 &&
            diastolic! >= 60 &&
            diastolic! <= 90;
      case HealthDataType.heartRate:
        return heartRate != null && heartRate! >= 60 && heartRate! <= 100;
      case HealthDataType.bloodGlucose:
        if (bloodGlucose == null) return false;
        if (isFasting) {
          return bloodGlucose! >= 3.9 && bloodGlucose! <= 6.1;
        } else {
          return bloodGlucose! < 7.8;
        }
      case HealthDataType.weight:
        return true; // 体重不自动判断
    }
  }

  Map<String, dynamic> toJson() => {
        'type': type.name,
        'systolic': systolic,
        'diastolic': diastolic,
        'heart_rate': heartRate,
        'blood_glucose': bloodGlucose,
        'is_fasting': isFasting,
        'weight': weight,
        'note': note,
        'timestamp': timestamp.toIso8601String(),
      };

  factory HealthRecord.fromJson(Map<String, dynamic> json, {String? id}) {
    final typeStr = json['type'] as String? ?? 'bloodPressure';
    return HealthRecord(
      id: id ?? json['id']?.toString(),
      type: HealthDataType.values.firstWhere(
        (e) => e.name == typeStr,
        orElse: () => HealthDataType.bloodPressure,
      ),
      systolic: json['systolic'] as int?,
      diastolic: json['diastolic'] as int?,
      heartRate: json['heart_rate'] as int?,
      bloodGlucose: (json['blood_glucose'] as num?)?.toDouble(),
      isFasting: json['is_fasting'] as bool? ?? true,
      weight: (json['weight'] as num?)?.toDouble(),
      note: json['note'] as String?,
      timestamp:
          DateTime.tryParse(json['timestamp'] as String? ?? '') ?? DateTime.now(),
    );
  }

  /// 兼容旧数据（没有 type 字段的记录默认当作血压）
  factory HealthRecord.fromLegacyJson(Map<String, dynamic> json, {String? id}) {
    return HealthRecord(
      id: id ?? json['id']?.toString(),
      type: HealthDataType.bloodPressure,
      systolic: _parseBpSystolic(json['blood_pressure']),
      diastolic: _parseBpDiastolic(json['blood_pressure']),
      heartRate: json['heart_rate'] as int?,
      timestamp:
          DateTime.tryParse(json['timestamp'] as String? ?? '') ?? DateTime.now(),
    );
  }

  static int? _parseBpSystolic(dynamic bp) {
    if (bp == null) return null;
    final parts = bp.toString().split('/');
    return int.tryParse(parts[0].trim());
  }

  static int? _parseBpDiastolic(dynamic bp) {
    if (bp == null) return null;
    final parts = bp.toString().split('/');
    return parts.length > 1 ? int.tryParse(parts[1].trim()) : null;
  }
}
