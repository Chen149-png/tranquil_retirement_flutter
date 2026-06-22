class FamilyBinding {
  final String? id;
  final String bindingCode;
  final String familyMemberName;
  final String phoneNumber;
  final DateTime bindTime;
  final bool isBound;

  FamilyBinding({
    this.id,
    required this.bindingCode,
    required this.familyMemberName,
    required this.phoneNumber,
    required this.bindTime,
    this.isBound = false,
  });

  Map<String, dynamic> toJson() => {
        'binding_code': bindingCode,
        'family_member_name': familyMemberName,
        'phone_number': phoneNumber,
        'bind_time': bindTime.toIso8601String(),
        'is_bound': isBound,
      };

  factory FamilyBinding.fromJson(Map<String, dynamic> json, {String? id}) {
    return FamilyBinding(
      id: id ?? json['id']?.toString(),
      bindingCode: json['binding_code'] ?? '',
      familyMemberName: json['family_member_name'] ?? '',
      phoneNumber: json['phone_number'] ?? '',
      bindTime: DateTime.tryParse(json['bind_time'] ?? '') ?? DateTime.now(),
      isBound: json['is_bound'] ?? false,
    );
  }
}
