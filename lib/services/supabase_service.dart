import 'package:supabase_flutter/supabase_flutter.dart';
import 'api_config.dart';

class SupabaseService {

  static SupabaseClient? _client;
  static SupabaseClient get client {
    if (_client == null) {
      throw StateError('SupabaseService 未初始化，请先调用 SupabaseService.init()');
    }
    return _client!;
  }

  static Future<void> init() async {
    await Supabase.initialize(
      url: ApiConfig.supabaseUrl,
      anonKey: ApiConfig.supabaseAnonKey,  // ignore: deprecated_member_use
    );
    _client = Supabase.instance.client;
  }

  // ============ 健康记录 ============
  static Future<List<Map<String, dynamic>>> getHealthRecords() async {
    final data = await client
        .from('health_records')
        .select()
        .order('timestamp', ascending: false);
    return List<Map<String, dynamic>>.from(data);
  }

  static Future<void> addHealthRecord(Map<String, dynamic> record) async {
    await client.from('health_records').insert(record);
  }

  static Future<void> deleteHealthRecord(String id) async {
    await client.from('health_records').delete().eq('id', id);
  }

  // ============ 用药提醒 ============
  static Future<List<Map<String, dynamic>>> getMedicineReminders() async {
    final data =
        await client.from('medicine_reminders').select().order('hour');
    return List<Map<String, dynamic>>.from(data);
  }

  static Future<void> addMedicineReminder(Map<String, dynamic> reminder) async {
    await client.from('medicine_reminders').insert(reminder);
  }

  static Future<void> updateMedicineReminder(
      String id, Map<String, dynamic> data) async {
    await client.from('medicine_reminders').update(data).eq('id', id);
  }

  static Future<void> deleteMedicineReminder(String id) async {
    await client.from('medicine_reminders').delete().eq('id', id);
  }

  // ============ 服药记录 ============
  static Future<List<Map<String, dynamic>>> getIntakeRecords({int days = 7}) async {
    final cutoff = DateTime.now().subtract(Duration(days: days));
    final data = await client
        .from('medicine_intake_records')
        .select()
        .gte('scheduled_time', cutoff.toIso8601String())
        .order('scheduled_time', ascending: false);
    return List<Map<String, dynamic>>.from(data);
  }

  static Future<void> addIntakeRecord(Map<String, dynamic> record) async {
    await client.from('medicine_intake_records').insert(record);
  }

  // ============ 紧急联系人 ============
  static Future<List<Map<String, dynamic>>> getEmergencyContacts() async {
    final data = await client.from('emergency_contacts').select();
    return List<Map<String, dynamic>>.from(data);
  }

  static Future<void> saveEmergencyContact(Map<String, dynamic> contact) async {
    // 如果设置为主联系人，先取消其他
    if (contact['is_primary'] == true) {
      await client
          .from('emergency_contacts')
          .update({'is_primary': false})
          .neq('phone_number', contact['phone_number']);
    }
    // 检查是否已存在（按电话号码）
    final existing = await client
        .from('emergency_contacts')
        .select()
        .eq('phone_number', contact['phone_number']);
    if (existing.isNotEmpty) {
      await client
          .from('emergency_contacts')
          .update(contact)
          .eq('phone_number', contact['phone_number']);
    } else {
      await client.from('emergency_contacts').insert(contact);
    }
  }

  static Future<void> deleteEmergencyContact(String id) async {
    await client.from('emergency_contacts').delete().eq('id', id);
  }

  // ============ 家庭地址 ============
  static Future<Map<String, dynamic>?> getHomeLocation() async {
    final data = await client.from('home_locations').select().limit(1);
    return data.isNotEmpty ? Map<String, dynamic>.from(data.first) : null;
  }

  static Future<void> saveHomeLocation(Map<String, dynamic> location) async {
    final existing = await client.from('home_locations').select().limit(1);
    if (existing.isNotEmpty) {
      await client
          .from('home_locations')
          .update(location)
          .eq('id', existing.first['id']);
    } else {
      await client.from('home_locations').insert(location);
    }
  }

  // ============ 家庭绑定 ============
  static Future<void> createBindingCode(Map<String, dynamic> binding) async {
    await client.from('family_bindings').insert(binding);
  }

  static Future<Map<String, dynamic>?> findBindingCode(String code) async {
    final data = await client
        .from('family_bindings')
        .select()
        .eq('binding_code', code)
        .eq('is_bound', false)
        .maybeSingle();
    return data;
  }

  static Future<void> confirmBinding(String code, String childName) async {
    await client
        .from('family_bindings')
        .update({'is_bound': true, 'child_name': childName})
        .eq('binding_code', code);
  }

  // ============ 老人位置上报 ============
  static Future<void> reportLocation(Map<String, dynamic> location) async {
    await client.from('elder_locations').insert(location);
  }

  static Future<Map<String, dynamic>?> getLatestElderLocation(
      String bindingCode) async {
    // 通过绑定码查找老人最新位置
    final data = await client
        .from('elder_locations')
        .select()
        .eq('binding_code', bindingCode)
        .order('timestamp', ascending: false)
        .limit(1)
        .maybeSingle();
    return data;
  }
}
