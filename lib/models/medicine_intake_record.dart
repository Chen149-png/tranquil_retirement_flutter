/// 用药记录：记录每次服药的情况
class MedicineIntakeRecord {
  final String? id;
  final String medicineName;
  final DateTime scheduledTime;
  final DateTime? intakeTime;
  final IntakeStatus status;
  final String? note;
  final String? dosage;

  MedicineIntakeRecord({
    this.id,
    required this.medicineName,
    required this.scheduledTime,
    this.intakeTime,
    this.status = IntakeStatus.pending,
    this.note,
    this.dosage,
  });

  Map<String, dynamic> toJson() => {
        'medicine_name': medicineName,
        'scheduled_time': scheduledTime.toIso8601String(),
        'intake_time': intakeTime?.toIso8601String(),
        'status': status.name,
        'note': note,
        'dosage': dosage,
      };

  factory MedicineIntakeRecord.fromJson(Map<String, dynamic> json, {String? id}) {
    return MedicineIntakeRecord(
      id: id ?? json['id']?.toString(),
      medicineName: json['medicine_name'] ?? '',
      scheduledTime: DateTime.tryParse(json['scheduled_time'] ?? '') ?? DateTime.now(),
      intakeTime: json['intake_time'] != null
          ? DateTime.tryParse(json['intake_time'])
          : null,
      status: IntakeStatus.values.firstWhere(
        (s) => s.name == json['status'],
        orElse: () => IntakeStatus.pending,
      ),
      note: json['note'],
      dosage: json['dosage'],
    );
  }

  MedicineIntakeRecord copyWith({
    String? id,
    String? medicineName,
    DateTime? scheduledTime,
    DateTime? intakeTime,
    IntakeStatus? status,
    String? note,
    String? dosage,
  }) {
    return MedicineIntakeRecord(
      id: id ?? this.id,
      medicineName: medicineName ?? this.medicineName,
      scheduledTime: scheduledTime ?? this.scheduledTime,
      intakeTime: intakeTime ?? this.intakeTime,
      status: status ?? this.status,
      note: note ?? this.note,
      dosage: dosage ?? this.dosage,
    );
  }
}

/// 服药状态
enum IntakeStatus {
  pending,   // 待服用
  taken,     // 已服用
  skipped,   // 跳过
  missed,    // 漏服（超时未服用）
}
