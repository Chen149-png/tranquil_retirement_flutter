import 'dart:io' show Platform;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../providers/app_provider.dart';
import '../../providers/health_provider.dart';
import '../../providers/emergency_provider.dart';
import '../../providers/location_provider.dart';
import '../../providers/medicine_provider.dart';
import '../../services/ai_service.dart';

class ChildDashboardTab extends StatefulWidget {
  const ChildDashboardTab({super.key});

  @override
  State<ChildDashboardTab> createState() => _ChildDashboardTabState();
}

class _ChildDashboardTabState extends State<ChildDashboardTab> {
  final _aiQueryController = TextEditingController();
  String _aiResponse = '';

  bool _aiLoading = false;

  Future<void> _aiQuery() async {
    final query = _aiQueryController.text.trim();
    if (query.isEmpty || _aiLoading) return;

    setState(() {
      _aiLoading = true;
      _aiResponse = '';
    });

    // 收集长辈的当前数据作为上下文
    final healthProvider = context.read<HealthProvider>();
    final locationProvider = context.read<LocationProvider>();
    final emergencyProvider = context.read<EmergencyProvider>();
    final medicineProvider = context.read<MedicineProvider>();

    final contextInfo = StringBuffer();
    contextInfo.writeln('【长辈当前数据】');

    // 健康数据
    final healthRecords = healthProvider.records;
    if (healthRecords.isNotEmpty) {
      contextInfo.writeln('健康记录（共${healthRecords.length}条）：');
      for (final r in healthRecords.take(5)) {
        contextInfo.writeln('- ${r.timestamp}: 血压${r.bloodPressureText}, 心率${r.heartRate}bpm');
      }
    } else {
      contextInfo.writeln('暂无健康记录');
    }

    // 位置信息
    final homeLoc = locationProvider.homeLocation;
    if (homeLoc != null) {
      contextInfo.writeln('家庭地址: ${homeLoc.address}（经纬度: ${homeLoc.latitude.toStringAsFixed(4)}, ${homeLoc.longitude.toStringAsFixed(4)}）');
      contextInfo.writeln('位置守护: ${locationProvider.guardEnabled ? "已开启" : "未开启"}');
    } else {
      contextInfo.writeln('家庭地址: 未设置');
    }

    // 紧急联系人
    final contacts = emergencyProvider.contacts;
    if (contacts.isNotEmpty) {
      contextInfo.writeln('紧急联系人（共${contacts.length}个）：');
      for (final c in contacts) {
        contextInfo.writeln('- ${c.name}（${c.relationship}）: ${c.phoneNumber}${c.isPrimary ? " [主联系人]" : ""}');
      }
    } else {
      contextInfo.writeln('紧急联系人: 未设置');
    }

    // 用药提醒
    final reminders = medicineProvider.reminders;
    if (reminders.isNotEmpty) {
      contextInfo.writeln('用药提醒（共${reminders.length}个）：');
      for (final r in reminders.where((r) => r.isEnabled)) {
        contextInfo.writeln('- ${r.medicineName}: 每天${r.hour.toString().padLeft(2, '0')}:${r.minute.toString().padLeft(2, '0')}');
      }
    } else {
      contextInfo.writeln('用药提醒: 未设置');
    }

    final prompt = '${contextInfo.toString()}\n\n用户问题: $query\n\n请根据以上长辈数据，简洁、温暖地回答用户问题。';

    try {
      final response = await AiService.chat(userMessage: prompt);
      setState(() {
        _aiResponse = response;
      });
    } catch (e) {
      setState(() {
        _aiResponse = 'AI 查询失败: $e';
      });
    } finally {
      setState(() {
        _aiQueryController.clear();
        _aiLoading = false;
      });
    }
  }

  Future<void> _navigateToElder() async {
    final homeLoc = context.read<LocationProvider>().homeLocation;
    if (homeLoc == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('长辈尚未设置家庭地址')),
      );
      return;
    }

    // 跨平台导航：iOS 用 Apple Maps，Android 用高德地图（国内可用）
    final uri = Platform.isIOS
        ? Uri.parse(
            'https://maps.apple.com/?daddr=${homeLoc.latitude},${homeLoc.longitude}',
          )
        : Uri.parse(
            'https://uri.amap.com/navigation?to=${homeLoc.longitude},${homeLoc.latitude},&mode=car',
          );
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  @override
  void dispose() {
    _aiQueryController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final appProvider = context.watch<AppProvider>();
    final healthProvider = context.watch<HealthProvider>();
    final emergencyProvider = context.watch<EmergencyProvider>();
    final locationProvider = context.watch<LocationProvider>();
    final medicineProvider = context.watch<MedicineProvider>();
    final theme = Theme.of(context);
    final primaryContact = emergencyProvider.primaryContact;

    return Scaffold(
      appBar: AppBar(
        title: const Text('子女看板'),
        backgroundColor: theme.colorScheme.primaryContainer,
        actions: [
          IconButton(
            icon: const Icon(Icons.elderly),
            tooltip: '切换到长辈端',
            onPressed: () => appProvider.switchRole('elder'),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 长辈状态卡片
            Text('长辈状态',
                style: theme.textTheme.titleLarge
                    ?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),

            // 位置卡片
            Card(
              child: ListTile(
                leading: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.blue.withAlpha(26),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.location_on, color: Colors.blue),
                ),
                title: const Text('家庭地址'),
                subtitle: Text(
                  locationProvider.homeAddress,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                trailing: IconButton(
                  icon: const Icon(Icons.navigation, color: Colors.blue),
                  onPressed: _navigateToElder,
                ),
              ),
            ),

            // 健康卡片
            Card(
              child: ListTile(
                leading: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.red.withAlpha(26),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.favorite, color: Colors.red),
                ),
                title: const Text('健康数据'),
                subtitle: Text(
                  healthProvider.records.isNotEmpty
                      ? '最近血压: ${healthProvider.records.first.bloodPressureText}\n'
                          '心率: ${healthProvider.records.first.heartRate} bpm'
                      : '暂无健康记录',
                ),
                isThreeLine: healthProvider.records.isNotEmpty,
              ),
            ),

            // 紧急联系人卡片
            Card(
              child: ListTile(
                leading: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.orange.withAlpha(26),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child:
                      const Icon(Icons.contact_emergency, color: Colors.orange),
                ),
                title: const Text('紧急联系人'),
                subtitle: Text(
                  primaryContact != null
                      ? '${primaryContact.name} - ${primaryContact.phoneNumber}'
                      : '未设置',
                ),
                trailing: primaryContact != null
                    ? IconButton(
                        icon: const Icon(Icons.phone, color: Colors.green),
                        onPressed: () async {
                          final uri = Uri(
                              scheme: 'tel', path: primaryContact.phoneNumber);
                          if (await canLaunchUrl(uri)) {
                            await launchUrl(uri,
                                mode: LaunchMode.externalApplication);
                          }
                        },
                      )
                    : null,
              ),
            ),

            // 用药情况卡片
            Card(
              child: ListTile(
                leading: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.green.withAlpha(26),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.medication, color: Colors.green),
                ),
                title: const Text('今日服药'),
                subtitle: Text(
                  medicineProvider.todayTotalCount > 0
                      ? '${medicineProvider.todayTakenCount} / ${medicineProvider.todayTotalCount} 项已完成'
                      : '暂无用药提醒',
                ),
                trailing: medicineProvider.todayTotalCount > 0
                    ? SizedBox(
                        width: 36, height: 36,
                        child: CircularProgressIndicator(
                          value: medicineProvider.todayCompletionRate,
                          strokeWidth: 4,
                          backgroundColor: Colors.grey.shade200,
                          valueColor: AlwaysStoppedAnimation<Color>(
                            medicineProvider.todayCompletionRate == 1.0
                                ? Colors.green
                                : Colors.orange,
                          ),
                        ),
                      )
                    : null,
              ),
            ),

            const SizedBox(height: 24),

            // AI 查询助手
            Text('AI 助手查询',
                style: theme.textTheme.titleLarge
                    ?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _aiQueryController,
                            decoration: const InputDecoration(
                              hintText: '查询长辈状态，如: 血压、心率、位置...',
                              border: OutlineInputBorder(),
                              prefixIcon: Icon(Icons.smart_toy),
                            ),
                            onSubmitted: _aiLoading ? null : (_) => _aiQuery(),
                          ),
                        ),
                        const SizedBox(width: 12),
                        FilledButton(
                          onPressed: _aiLoading ? null : _aiQuery,
                          child: _aiLoading
                              ? const SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                              : const Text('查询'),
                        ),
                      ],
                    ),
                    if (_aiResponse.isNotEmpty) ...[
                      const SizedBox(height: 16),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: theme.colorScheme.surfaceContainerHighest,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(_aiResponse,
                            style: theme.textTheme.bodyMedium),
                      ),
                    ],
                  ],
                ),
              ),
            ),

            const SizedBox(height: 24),

            // 绑定状态
            if (appProvider.bindingCode == null)
              Card(
                color: Colors.orange.shade50,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      const Icon(Icons.link_off, color: Colors.orange),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          '尚未绑定长辈设备\n请前往设置页面输入绑定码',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: Colors.orange.shade800,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
