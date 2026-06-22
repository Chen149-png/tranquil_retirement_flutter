import 'package:flutter/material.dart';

/// 服药频率
enum MedicineFrequency {
  daily,       // 每日
  everyOther,  // 隔日
  weekly,      // 每周一次
  custom,      // 自定义
}

/// 服药时间段
enum MedicinePeriod {
  morning,   // 早晨
  noon,      // 中午
  evening,   // 晚上
  night,     // 睡前
}

/// 剂量单位
enum DosageUnit {
  tablet,  // 片
  pill,    // 粒
  ml,      // ml
  mg,      // mg
  bag,     // 包
}

class MedicineReminder {
  final String? id;
  final String medicineName;
  final int hour;
  final int minute;
  final bool isEnabled;
  final DateTime timestamp;
  final String? dosage;           // 剂量数值，如"1"
  final DosageUnit? dosageUnit;   // 剂量单位
  final MedicineFrequency frequency; // 服用频率
  final MedicinePeriod period;    // 服用时间段
  final String? note;             // 注意事项，如"饭后服用"

  MedicineReminder({
    this.id,
    required this.medicineName,
    required this.hour,
    required this.minute,
    this.isEnabled = true,
    required this.timestamp,
    this.dosage,
    this.dosageUnit,
    this.frequency = MedicineFrequency.daily,
    this.period = MedicinePeriod.morning,
    this.note,
  });

  /// 完整的剂量显示文字
  String get dosageText {
    if (dosage == null || dosage!.isEmpty) return '';
    final unitText = dosageUnit?.displayName ?? '';
    return '$dosage$unitText';
  }

  /// 完整的用量说明
  String get instructionText {
    final parts = <String>[];
    if (dosageText.isNotEmpty) parts.add(dosageText);
    if (note != null && note!.isNotEmpty) parts.add(note!);
    return parts.join(' · ');
  }

  Map<String, dynamic> toJson() => {
        'medicine_name': medicineName,
        'hour': hour,
        'minute': minute,
        'is_enabled': isEnabled,
        'timestamp': timestamp.toIso8601String(),
        'dosage': dosage,
        'dosage_unit': dosageUnit?.name,
        'frequency': frequency.name,
        'period': period.name,
        'note': note,
      };

  factory MedicineReminder.fromJson(Map<String, dynamic> json, {String? id}) {
    return MedicineReminder(
      id: id ?? json['id']?.toString(),
      medicineName: json['medicine_name'] ?? '',
      hour: json['hour'] ?? 8,
      minute: json['minute'] ?? 0,
      isEnabled: json['is_enabled'] ?? true,
      timestamp: DateTime.tryParse(json['timestamp'] ?? '') ?? DateTime.now(),
      dosage: json['dosage']?.toString(),
      dosageUnit: _parseDosageUnit(json['dosage_unit']),
      frequency: _parseFrequency(json['frequency']),
      period: _parsePeriod(json['period']),
      note: json['note'],
    );
  }

  MedicineReminder copyWith({
    String? id,
    String? medicineName,
    int? hour,
    int? minute,
    bool? isEnabled,
    DateTime? timestamp,
    String? dosage,
    DosageUnit? dosageUnit,
    MedicineFrequency? frequency,
    MedicinePeriod? period,
    String? note,
    bool clearDosage = false,
    bool clearDosageUnit = false,
    bool clearNote = false,
  }) {
    return MedicineReminder(
      id: id ?? this.id,
      medicineName: medicineName ?? this.medicineName,
      hour: hour ?? this.hour,
      minute: minute ?? this.minute,
      isEnabled: isEnabled ?? this.isEnabled,
      timestamp: timestamp ?? this.timestamp,
      dosage: clearDosage ? null : (dosage ?? this.dosage),
      dosageUnit: clearDosageUnit ? null : (dosageUnit ?? this.dosageUnit),
      frequency: frequency ?? this.frequency,
      period: period ?? this.period,
      note: clearNote ? null : (note ?? this.note),
    );
  }

  String get timeString =>
      '${hour.toString().padLeft(2, '0')}:${minute.toString().padLeft(2, '0')}';

  /// 时间段对应的默认时间
  static TimeOfDay defaultTimeFor(MedicinePeriod period) {
    switch (period) {
      case MedicinePeriod.morning: return const TimeOfDay(hour: 7, minute: 30);
      case MedicinePeriod.noon:    return const TimeOfDay(hour: 12, minute: 0);
      case MedicinePeriod.evening: return const TimeOfDay(hour: 18, minute: 30);
      case MedicinePeriod.night:   return const TimeOfDay(hour: 21, minute: 0);
    }
  }

  /// 时间段的显示名称
  String get periodLabel {
    switch (period) {
      case MedicinePeriod.morning: return '早晨';
      case MedicinePeriod.noon:    return '中午';
      case MedicinePeriod.evening: return '晚上';
      case MedicinePeriod.night:   return '睡前';
    }
  }

  static MedicineFrequency _parseFrequency(dynamic val) {
    if (val == null) return MedicineFrequency.daily;
    return MedicineFrequency.values.firstWhere(
      (e) => e.name == val.toString(),
      orElse: () => MedicineFrequency.daily,
    );
  }

  static MedicinePeriod _parsePeriod(dynamic val) {
    if (val == null) return MedicinePeriod.morning;
    return MedicinePeriod.values.firstWhere(
      (e) => e.name == val.toString(),
      orElse: () => MedicinePeriod.morning,
    );
  }

  static DosageUnit? _parseDosageUnit(dynamic val) {
    if (val == null) return null;
    return DosageUnit.values.firstWhere(
      (e) => e.name == val.toString(),
      orElse: () => DosageUnit.tablet,
    );
  }
}

extension DosageUnitDisplay on DosageUnit {
  String get displayName {
    switch (this) {
      case DosageUnit.tablet: return '片';
      case DosageUnit.pill:   return '粒';
      case DosageUnit.ml:     return 'ml';
      case DosageUnit.mg:     return 'mg';
      case DosageUnit.bag:    return '包';
    }
  }
}

extension MedicineFrequencyDisplay on MedicineFrequency {
  String get displayName {
    switch (this) {
      case MedicineFrequency.daily:      return '每日';
      case MedicineFrequency.everyOther: return '隔日';
      case MedicineFrequency.weekly:     return '每周一次';
      case MedicineFrequency.custom:     return '自定义';
    }
  }
}
