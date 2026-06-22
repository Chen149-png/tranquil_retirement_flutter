class EmergencyContact {
  final String? id;
  final String name;
  final String phoneNumber;
  final String relationship; // 儿子/女儿/配偶/医生/朋友/其他
  final bool isPrimary;

  EmergencyContact({
    this.id,
    required this.name,
    required this.phoneNumber,
    required this.relationship,
    this.isPrimary = false,
  });

  /// 脱敏显示手机号
  String get maskedPhone {
    if (phoneNumber.length == 11) {
      return '${phoneNumber.substring(0, 3)} **** ${phoneNumber.substring(7)}';
    }
    return phoneNumber;
  }

  Map<String, dynamic> toJson() => {
        'name': name,
        'phone_number': phoneNumber,
        'relationship': relationship,
        'is_primary': isPrimary,
      };

  factory EmergencyContact.fromJson(Map<String, dynamic> json, {String? id}) {
    return EmergencyContact(
      id: id ?? json['id']?.toString(),
      name: json['name'] ?? '',
      phoneNumber: json['phone_number'] ?? '',
      relationship: json['relationship'] ?? '其他',
      isPrimary: json['is_primary'] ?? false,
    );
  }

  EmergencyContact copyWith({
    String? id,
    String? name,
    String? phoneNumber,
    String? relationship,
    bool? isPrimary,
  }) {
    return EmergencyContact(
      id: id ?? this.id,
      name: name ?? this.name,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      relationship: relationship ?? this.relationship,
      isPrimary: isPrimary ?? this.isPrimary,
    );
  }
}

/// 预定义关系列表
const defaultRelationships = ['儿子', '女儿', '配偶', '医生', '朋友', '其他'];
