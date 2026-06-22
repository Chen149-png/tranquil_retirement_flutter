import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../providers/medicine_provider.dart';
import '../../models/medicine_reminder.dart';
import '../../models/medicine_intake_record.dart';

// ============ 颜色常量 ============
class _Colors {
  static const cream = Color(0xFFFFF9F0);
  static const brick = Color(0xFFC45A1A);
  static const grayText = Color(0xFF333333);
  static const grayLight = Color(0xFF6B6B6B);
  static const success = Color(0xFF2D5A3D);
  static const divider = Color(0xFFE8DDD0);
}

class MedicineRemindPage extends StatefulWidget {
  const MedicineRemindPage({super.key});

  @override
  State<MedicineRemindPage> createState() => _MedicineRemindPageState();
}

class _MedicineRemindPageState extends State<MedicineRemindPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  // 添加/编辑表单
  final _nameController = TextEditingController();
  final _dosageController = TextEditingController();
  final _noteController = TextEditingController();

  TimeOfDay _selectedTime = const TimeOfDay(hour: 7, minute: 30);
  MedicinePeriod _selectedPeriod = MedicinePeriod.morning;
  MedicineFrequency _selectedFrequency = MedicineFrequency.daily;
  DosageUnit _selectedUnit = DosageUnit.tablet;
  bool _reminderEnabled = true;
  String _selectedNote = '';
  int? _editingIndex; // 编辑模式：非 null 表示编辑已有提醒

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _nameController.dispose();
    _dosageController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  // ---------- 打卡操作 ----------
  void _onToggleTaken(MedicineReminder reminder, MedicineProvider provider) {
    if (provider.isTakenToday(reminder)) return;
    provider.markAsTaken(reminder);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('已记录服用「${reminder.medicineName}」'),
        backgroundColor: _Colors.success,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  // ---------- 编辑提醒 ----------
  void _openEditSheet(int index, MedicineReminder reminder) {
    _editingIndex = index;
    _nameController.text = reminder.medicineName;
    _dosageController.text = reminder.dosage ?? '';
    _noteController.text = reminder.note ?? '';
    _selectedPeriod = reminder.period;
    _selectedTime = TimeOfDay(hour: reminder.hour, minute: reminder.minute);
    _selectedFrequency = reminder.frequency;
    _selectedUnit = reminder.dosageUnit ?? DosageUnit.tablet;
    _reminderEnabled = reminder.isEnabled;
    _selectedNote = reminder.note ?? '';

    _showAddSheet();
  }

  // ---------- 底部添加/编辑面板 ----------
  void _openAddSheet() {
    _editingIndex = null;
    _nameController.clear();
    _dosageController.clear();
    _noteController.clear();
    _selectedPeriod = MedicinePeriod.morning;
    _selectedTime = MedicineReminder.defaultTimeFor(MedicinePeriod.morning);
    _selectedFrequency = MedicineFrequency.daily;
    _selectedUnit = DosageUnit.tablet;
    _reminderEnabled = true;
    _selectedNote = '';

    _showAddSheet();
  }

  void _showAddSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _AddMedicineSheet(
        isEditing: _editingIndex != null,
        nameController: _nameController,
        dosageController: _dosageController,
        noteController: _noteController,
        selectedPeriod: _selectedPeriod,
        selectedTime: _selectedTime,
        selectedFrequency: _selectedFrequency,
        selectedUnit: _selectedUnit,
        reminderEnabled: _reminderEnabled,
        selectedNote: _selectedNote,
        onPeriodChanged: (p) {
          _selectedPeriod = p;
          _selectedTime = MedicineReminder.defaultTimeFor(p);
        },
        onTimeChanged: (t) => _selectedTime = t,
        onFrequencyChanged: (f) => _selectedFrequency = f,
        onUnitChanged: (u) => _selectedUnit = u,
        onReminderToggle: (v) => _reminderEnabled = v,
        onNoteChanged: (n) => _selectedNote = n,
        onSave: _onSave,
      ),
    );
  }

  void _onSave() {
    final name = _nameController.text.trim();
    if (name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('请输入药品名称')),
      );
      return;
    }
    final provider = context.read<MedicineProvider>();

    if (_editingIndex != null) {
      // 编辑模式
      final old = provider.reminders[_editingIndex!];
      final updated = MedicineReminder(
        id: old.id,
        medicineName: name,
        hour: _selectedTime.hour,
        minute: _selectedTime.minute,
        timestamp: old.timestamp,
        dosage:
            _dosageController.text.trim().isEmpty ? null : _dosageController.text.trim(),
        dosageUnit: _dosageController.text.trim().isEmpty ? null : _selectedUnit,
        frequency: _selectedFrequency,
        period: _selectedPeriod,
        note: _selectedNote.isEmpty ? null : _selectedNote,
        isEnabled: _reminderEnabled,
      );
      provider.updateReminder(_editingIndex!, updated);
    } else {
      // 添加模式
      final reminder = MedicineReminder(
        medicineName: name,
        hour: _selectedTime.hour,
        minute: _selectedTime.minute,
        timestamp: DateTime.now(),
        dosage:
            _dosageController.text.trim().isEmpty ? null : _dosageController.text.trim(),
        dosageUnit: _dosageController.text.trim().isEmpty ? null : _selectedUnit,
        frequency: _selectedFrequency,
        period: _selectedPeriod,
        note: _selectedNote.isEmpty ? null : _selectedNote,
        isEnabled: _reminderEnabled,
      );
      provider.addReminder(reminder);
    }
    Navigator.pop(context);
  }

  // ---------- 构建 ----------
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _Colors.cream,
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(),
            // Tab 栏
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: _Colors.divider, width: 1.5),
              ),
              child: TabBar(
                controller: _tabController,
                indicator: BoxDecoration(
                  color: _Colors.brick,
                  borderRadius: BorderRadius.circular(12),
                ),
                labelColor: Colors.white,
                unselectedLabelColor: _Colors.grayText,
                labelStyle: const TextStyle(
                    fontSize: 15, fontWeight: FontWeight.bold),
                unselectedLabelStyle: const TextStyle(
                    fontSize: 15, fontWeight: FontWeight.w500),
                tabs: const [
                  Tab(text: '今日用药'),
                  Tab(text: '本周统计'),
                ],
              ),
            ),
            Expanded(
              child: TabBarView(
                controller: _tabController,
                children: [
                  _buildTodayTab(),
                  _buildStatsTab(),
                ],
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: _buildFAB(),
    );
  }

  Widget _buildTodayTab() {
    final provider = context.watch<MedicineProvider>();
    final enabledReminders =
        provider.reminders.where((r) => r.isEnabled).toList();

    // 漏服提示
    final missed = provider.missedToday;

    // 按时间段分组
    final grouped = <MedicinePeriod, List<MedicineReminder>>{};
    for (final period in MedicinePeriod.values) {
      grouped[period] = enabledReminders
          .where((r) => r.period == period)
          .toList()
        ..sort((a, b) => a.timeString.compareTo(b.timeString));
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        children: [
          const SizedBox(height: 20),
          // 漏服警告
          if (missed.isNotEmpty) _buildMissedBanner(missed),
          _buildOverviewCard(provider),
          const SizedBox(height: 24),
          ...MedicinePeriod.values.map(
            (period) => _buildPeriodSection(
              period,
              grouped[period] ?? [],
              provider,
            ),
          ),
          const SizedBox(height: 120),
        ],
      ),
    );
  }

  Widget _buildStatsTab() {
    final provider = context.watch<MedicineProvider>();
    final stats = provider.weeklyStats;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 16),
          // 总览卡片
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: _Colors.brick,
              borderRadius: BorderRadius.circular(24),
              boxShadow: [
                BoxShadow(
                  color: _Colors.brick.withAlpha(64),
                  blurRadius: 28,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Column(
              children: [
                Text(
                  '本周完成率',
                  style: TextStyle(fontSize: 15, color: Colors.white70),
                ),
                const SizedBox(height: 8),
                Text(
                  '${(stats.completionRate * 100).toStringAsFixed(0)}%',
                  style: const TextStyle(
                    fontSize: 48,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _buildStatColumn('计划', '${stats.totalPlanned}', Colors.white70),
                    _buildStatColumn('已服', '${stats.totalTaken}', Colors.white),
                    _buildStatColumn('跳过', '${stats.totalSkipped}', Colors.white54),
                    _buildStatColumn(
                        '漏服', '${stats.totalMissed}',
                        stats.totalMissed > 0 ? Colors.orange.shade200 : Colors.white54),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // 每日柱状图
          Text('每日服药情况',
              style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: _Colors.grayText)),
          const SizedBox(height: 16),
          ...stats.dailyStats.entries.map((entry) {
            final stat = entry.value;
            final rate = stat.rate;
            final weekday = DateFormat('EEEE', 'zh_CN').format(stat.date);

            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Row(
                children: [
                  SizedBox(
                    width: 50,
                    child: Text(weekday.substring(2, 4),
                        style: TextStyle(
                            fontSize: 14, color: _Colors.grayLight)),
                  ),
                  Expanded(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(6),
                      child: LinearProgressIndicator(
                        value: rate,
                        minHeight: 24,
                        backgroundColor: Colors.grey.shade200,
                        valueColor: AlwaysStoppedAnimation<Color>(
                          rate >= 0.8
                              ? _Colors.success
                              : rate >= 0.5
                                  ? Colors.orange
                                  : Colors.red.shade400,
                        ),
                      ),
                    ),
                  ),
                  SizedBox(
                    width: 50,
                    child: Text(
                      '${stat.taken}/${stat.planned}',
                      textAlign: TextAlign.end,
                      style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                          color: _Colors.grayText),
                    ),
                  ),
                ],
              ),
            );
          }),
          const SizedBox(height: 24),

          // 最近服药记录
          Text('最近服药记录',
              style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: _Colors.grayText)),
          const SizedBox(height: 12),
          ...provider.getRecentRecords(7).take(10).map(
                (record) => _buildHistoryItem(record),
              ),
          const SizedBox(height: 100),
        ],
      ),
    );
  }

  Widget _buildStatColumn(String label, String value, Color color) {
    return Column(
      children: [
        Text(value,
            style: TextStyle(
                fontSize: 20, fontWeight: FontWeight.bold, color: color)),
        Text(label,
            style: TextStyle(fontSize: 13, color: Colors.white54)),
      ],
    );
  }

  Widget _buildHistoryItem(MedicineIntakeRecord record) {
    IconData icon;
    Color color;
    String statusText;

    switch (record.status) {
      case IntakeStatus.taken:
        icon = Icons.check_circle;
        color = _Colors.success;
        statusText = '已服用';
        break;
      case IntakeStatus.skipped:
        icon = Icons.skip_next;
        color = _Colors.grayLight;
        statusText = '已跳过';
        break;
      case IntakeStatus.missed:
        icon = Icons.warning;
        color = Colors.orange;
        statusText = '漏服';
        break;
      case IntakeStatus.pending:
        icon = Icons.schedule;
        color = _Colors.brick;
        statusText = '待服用';
        break;
    }

    final dateStr = DateFormat('M月d日 HH:mm').format(record.scheduledTime);
    final intakeStr = record.intakeTime != null
        ? '实际: ${DateFormat('HH:mm').format(record.intakeTime!)}'
        : '';

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _Colors.divider, width: 1),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 22),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(record.medicineName,
                    style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: _Colors.grayText)),
                Text(dateStr,
                    style: TextStyle(fontSize: 13, color: _Colors.grayLight)),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(statusText,
                  style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      color: color)),
              if (intakeStr.isNotEmpty)
                Text(intakeStr,
                    style: TextStyle(fontSize: 11, color: _Colors.grayLight)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMissedBanner(List<MedicineReminder> missed) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.orange.shade50,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.orange.shade200, width: 1.5),
      ),
      child: Row(
        children: [
          Icon(Icons.warning_amber_rounded,
              color: Colors.orange.shade700, size: 28),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('有 ${missed.length} 种药品漏服',
                    style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: Colors.orange.shade900)),
                const SizedBox(height: 4),
                Text(missed.map((m) => m.medicineName).join('、'),
                    style: TextStyle(
                        fontSize: 13, color: Colors.orange.shade800)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ---------- 顶部导航 ----------
  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
      child: Row(
        children: [
          _iconBtn(
            Icons.arrow_back,
            onTap: () => Navigator.pop(context),
          ),
          const Spacer(),
          Text(
            '用药提醒',
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: _Colors.grayText,
            ),
          ),
          const Spacer(),
          _iconBtn(
            Icons.add,
            color: _Colors.brick,
            onTap: _openAddSheet,
          ),
        ],
      ),
    );
  }

  Widget _iconBtn(IconData icon, {Color? color, VoidCallback? onTap}) {
    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
          ),
          child: Icon(icon, color: color ?? _Colors.grayText, size: 28),
        ),
      ),
    );
  }

  // ---------- 概览卡片 ----------
  Widget _buildOverviewCard(MedicineProvider provider) {
    final taken = provider.todayTakenCount;
    final total = provider.todayTotalCount;
    final rate = total > 0 ? taken / total : 0.0;
    final pending = total - taken;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: _Colors.brick,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: _Colors.brick.withAlpha(64),
            blurRadius: 28,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      '今日用药',
                      style: TextStyle(
                        fontSize: 15,
                        color: Colors.white70,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 4),
                    RichText(
                      text: TextSpan(
                        children: [
                          TextSpan(
                            text: '$total',
                            style: const TextStyle(
                              fontSize: 32,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                          const TextSpan(
                            text: ' 种药品',
                            style: TextStyle(
                              fontSize: 18,
                              color: Colors.white60,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: Colors.white.withAlpha(38),
                  borderRadius: BorderRadius.circular(16),
                ),
                child:
                    const Icon(Icons.medication, color: Colors.white, size: 28),
              ),
            ],
          ),
          const SizedBox(height: 20),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: total > 0 ? rate : 0,
              minHeight: 8,
              backgroundColor: Colors.white.withAlpha(77),
              valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              RichText(
                text: TextSpan(
                  children: [
                    const TextSpan(
                      text: '已服用 ',
                      style: TextStyle(fontSize: 15, color: Colors.white60),
                    ),
                    TextSpan(
                      text: '$taken',
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    TextSpan(
                      text: '/$total',
                      style:
                          const TextStyle(fontSize: 14, color: Colors.white54),
                    ),
                  ],
                ),
              ),
              const Spacer(),
              Text(
                total == 0
                    ? '暂无用药提醒'
                    : pending > 0
                        ? '待服用 $pending 种'
                        : '全部完成',
                style:
                    const TextStyle(fontSize: 14, color: Colors.white54),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ---------- 时间段分组 ----------
  Widget _buildPeriodSection(
    MedicinePeriod period,
    List<MedicineReminder> reminders,
    MedicineProvider provider,
  ) {
    final defaultTime = MedicineReminder.defaultTimeFor(period);
    final timeLabel =
        '${defaultTime.hour.toString().padLeft(2, '0')}:${defaultTime.minute.toString().padLeft(2, '0')}';

    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 4,
                height: 20,
                decoration: BoxDecoration(
                  color: _Colors.brick,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                period.displayName,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: _Colors.grayText,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                timeLabel,
                style: const TextStyle(
                  fontSize: 14,
                  color: _Colors.grayLight,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (reminders.isEmpty)
            _emptyPeriodCard()
          else
            ...reminders.map(
              (r) {
                final idx = provider.reminders.indexOf(r);
                return _buildMedicineCard(r, provider, idx);
              },
            ),
        ],
      ),
    );
  }

  Widget _emptyPeriodCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 28),
      decoration: BoxDecoration(
        color: Colors.white.withAlpha(153),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _Colors.divider, style: BorderStyle.solid, width: 1.5),
      ),
      child: const Center(
        child: Text(
          '暂无用药',
          style: TextStyle(fontSize: 16, color: _Colors.grayLight),
        ),
      ),
    );
  }

  // ---------- 药品卡片 ----------
  Widget _buildMedicineCard(
    MedicineReminder reminder,
    MedicineProvider provider,
    int index,
  ) {
    final isTaken = provider.isTakenToday(reminder);
    final record = provider.getTodayRecord(reminder);
    final isSkipped = record?.status == IntakeStatus.skipped;

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        elevation: 0,
        shadowColor: Colors.black.withAlpha(15),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () => _onToggleTaken(reminder, provider),
          onLongPress: () => _openEditSheet(index, reminder),
          child: AnimatedOpacity(
            opacity: isTaken || isSkipped ? 0.55 : 1.0,
            duration: const Duration(milliseconds: 300),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Row(
                children: [
                  _checkBox(isTaken, isSkipped),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          reminder.medicineName,
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: _Colors.grayText,
                            decoration: isTaken || isSkipped
                                ? TextDecoration.lineThrough
                                : null,
                            decorationColor: _Colors.grayLight,
                            decorationThickness: 1.5,
                          ),
                        ),
                        if (reminder.instructionText.isNotEmpty) ...[
                          const SizedBox(height: 4),
                          Text(
                            reminder.instructionText,
                            style: const TextStyle(
                              fontSize: 15,
                              color: _Colors.grayLight,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  // 编辑按钮
                  IconButton(
                    icon: const Icon(Icons.edit_outlined,
                        size: 18, color: _Colors.grayLight),
                    onPressed: () => _openEditSheet(index, reminder),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: isTaken
                          ? _Colors.success.withAlpha(20)
                          : isSkipped
                              ? _Colors.grayLight.withAlpha(20)
                              : _Colors.brick.withAlpha(20),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      isTaken
                          ? '已服用'
                          : isSkipped
                              ? '已跳过'
                              : '待服用',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color: isTaken
                            ? _Colors.success
                            : isSkipped
                                ? _Colors.grayLight
                                : _Colors.brick,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _checkBox(bool isTaken, bool isSkipped) {
    final checked = isTaken || isSkipped;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      width: 28,
      height: 28,
      decoration: BoxDecoration(
        color: checked ? _Colors.success : Colors.transparent,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: checked ? _Colors.success : _Colors.brick,
          width: 2.5,
        ),
      ),
      child: checked
          ? const Icon(Icons.check, color: Colors.white, size: 16)
          : null,
    );
  }

  // ---------- FAB ----------
  Widget _buildFAB() {
    return Container(
      width: 64,
      height: 64,
      margin: const EdgeInsets.only(bottom: 24, right: 4),
      decoration: BoxDecoration(
        color: _Colors.brick,
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: _Colors.brick.withAlpha(89),
            blurRadius: 20,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        shape: const CircleBorder(),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: _openAddSheet,
          child: const Icon(Icons.add, color: Colors.white, size: 32),
        ),
      ),
    );
  }
}

// ============ 底部添加/编辑面板 ============
class _AddMedicineSheet extends StatefulWidget {
  final bool isEditing;
  final TextEditingController nameController;
  final TextEditingController dosageController;
  final TextEditingController noteController;
  final MedicinePeriod selectedPeriod;
  final TimeOfDay selectedTime;
  final MedicineFrequency selectedFrequency;
  final DosageUnit selectedUnit;
  final bool reminderEnabled;
  final String selectedNote;
  final ValueChanged<MedicinePeriod> onPeriodChanged;
  final ValueChanged<TimeOfDay> onTimeChanged;
  final ValueChanged<MedicineFrequency> onFrequencyChanged;
  final ValueChanged<DosageUnit> onUnitChanged;
  final ValueChanged<bool> onReminderToggle;
  final ValueChanged<String> onNoteChanged;
  final VoidCallback onSave;

  const _AddMedicineSheet({
    required this.isEditing,
    required this.nameController,
    required this.dosageController,
    required this.noteController,
    required this.selectedPeriod,
    required this.selectedTime,
    required this.selectedFrequency,
    required this.selectedUnit,
    required this.reminderEnabled,
    required this.selectedNote,
    required this.onPeriodChanged,
    required this.onTimeChanged,
    required this.onFrequencyChanged,
    required this.onUnitChanged,
    required this.onReminderToggle,
    required this.onNoteChanged,
    required this.onSave,
  });

  @override
  State<_AddMedicineSheet> createState() => _AddMedicineSheetState();
}

class _AddMedicineSheetState extends State<_AddMedicineSheet> {
  late MedicinePeriod _period;
  late TimeOfDay _time;
  late MedicineFrequency _frequency;
  late DosageUnit _unit;
  late bool _reminderEnabled;
  late String _selectedNote;

  @override
  void initState() {
    super.initState();
    _period = widget.selectedPeriod;
    _time = widget.selectedTime;
    _frequency = widget.selectedFrequency;
    _unit = widget.selectedUnit;
    _reminderEnabled = widget.reminderEnabled;
    _selectedNote = widget.selectedNote;
  }

  static const _notes = ['饭后服用', '空腹服用', '随餐服用', '温水送服'];

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.92,
      ),
      decoration: const BoxDecoration(
        color: _Colors.cream,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        boxShadow: [
          BoxShadow(
            color: Colors.black26,
            blurRadius: 40,
            offset: Offset(0, -8),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(height: 12),
          Container(
            width: 40,
            height: 5,
            decoration: BoxDecoration(
              color: _Colors.grayLight.withAlpha(77),
              borderRadius: BorderRadius.circular(3),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  widget.isEditing ? '编辑用药提醒' : '添加用药提醒',
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: _Colors.grayText,
                  ),
                ),
                Material(
                  color: Colors.transparent,
                  borderRadius: BorderRadius.circular(12),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(12),
                    onTap: () => Navigator.pop(context),
                    child: Container(
                      width: 40,
                      height: 40,
                      alignment: Alignment.center,
                      child: const Icon(Icons.close,
                          color: _Colors.grayLight, size: 24),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Flexible(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 40),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildLabel('药品名称', required: true),
                  const SizedBox(height: 12),
                  _buildTextField(widget.nameController, hint: '请输入药品名称'),
                  const SizedBox(height: 24),

                  _buildLabel('服用剂量', required: true),
                  const SizedBox(height: 12),
                  _buildDosageRow(),
                  const SizedBox(height: 24),

                  _buildLabel('服用频率'),
                  const SizedBox(height: 12),
                  _buildFrequencyGrid(),
                  const SizedBox(height: 24),

                  _buildLabel('服用时间', required: true),
                  const SizedBox(height: 12),
                  _buildPeriodChips(),
                  const SizedBox(height: 12),
                  _buildTimePicker(),
                  const SizedBox(height: 24),

                  _buildLabel('注意事项', optional: true),
                  const SizedBox(height: 12),
                  _buildNoteChips(),
                  const SizedBox(height: 12),
                  _buildTextField(widget.noteController, hint: '其他注意事项...'),
                  const SizedBox(height: 24),

                  _buildReminderToggle(),
                  const SizedBox(height: 32),

                  _buildActionButtons(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLabel(String text, {bool required = false, bool optional = false}) {
    return Row(
      children: [
        Text(text,
            style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: _Colors.grayText)),
        if (required)
          const Text(' *',
              style: TextStyle(fontSize: 16, color: _Colors.brick)),
        if (optional)
          const Text(' （可选）',
              style: TextStyle(fontSize: 14, color: _Colors.grayLight)),
      ],
    );
  }

  Widget _buildTextField(TextEditingController controller, {String hint = ''}) {
    return TextField(
      controller: controller,
      style: const TextStyle(fontSize: 17, color: _Colors.grayText),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(color: _Colors.grayLight.withAlpha(153)),
        filled: true,
        fillColor: Colors.white,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: _Colors.divider, width: 2),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: _Colors.divider, width: 2),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: _Colors.brick, width: 2),
        ),
      ),
    );
  }

  Widget _buildDosageRow() {
    return Row(
      children: [
        Expanded(
          child: _buildTextField(widget.dosageController, hint: '如：1'),
        ),
        const SizedBox(width: 12),
        SizedBox(
          width: 100,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: _Colors.divider, width: 2),
            ),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<DosageUnit>(
                value: _unit,
                isExpanded: true,
                style:
                    const TextStyle(fontSize: 16, color: _Colors.grayText),
                items: DosageUnit.values
                    .map((u) => DropdownMenuItem(
                          value: u,
                          child: Text(u.displayName),
                        ))
                    .toList(),
                onChanged: (v) {
                  if (v != null) {
                    setState(() => _unit = v);
                    widget.onUnitChanged(v);
                  }
                },
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildFrequencyGrid() {
    return Wrap(
      spacing: 12,
      runSpacing: 12,
      children: MedicineFrequency.values.map((freq) {
        final selected = _frequency == freq;
        return GestureDetector(
          onTap: () {
            setState(() => _frequency = freq);
            widget.onFrequencyChanged(freq);
          },
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding:
                const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
            decoration: BoxDecoration(
              color: selected ? _Colors.brick : Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: selected ? _Colors.brick : _Colors.divider,
                width: 2,
              ),
            ),
            child: Text(
              freq.displayName,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w500,
                color: selected ? Colors.white : _Colors.grayText,
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildPeriodChips() {
    return Wrap(
      spacing: 12,
      runSpacing: 12,
      children: MedicinePeriod.values.map((period) {
        final selected = _period == period;
        return GestureDetector(
          onTap: () {
            setState(() {
              _period = period;
              _time = MedicineReminder.defaultTimeFor(period);
            });
            widget.onPeriodChanged(period);
            widget.onTimeChanged(MedicineReminder.defaultTimeFor(period));
          },
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding:
                const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            decoration: BoxDecoration(
              color: selected ? _Colors.brick : Colors.white,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(
                color: selected ? _Colors.brick : _Colors.divider,
                width: 2,
              ),
            ),
            child: Text(
              period.displayName,
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w500,
                color: selected ? Colors.white : _Colors.grayText,
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildTimePicker() {
    return GestureDetector(
      onTap: () async {
        final time = await showTimePicker(
          context: context,
          initialTime: _time,
          builder: (context, child) {
            return Theme(
              data: Theme.of(context).copyWith(
                colorScheme:
                    ColorScheme.light(primary: _Colors.brick),
              ),
              child: child!,
            );
          },
        );
        if (time != null) {
          setState(() => _time = time);
          widget.onTimeChanged(time);
        }
      },
      child: Container(
        padding:
            const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: _Colors.divider, width: 2),
        ),
        child: Row(
          children: [
            const Text('具体时间',
                style:
                    TextStyle(fontSize: 15, color: _Colors.grayLight)),
            const Spacer(),
            Text(
              _time.format(context),
              style: const TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w500,
                color: _Colors.grayText,
              ),
            ),
            const SizedBox(width: 8),
            const Icon(Icons.access_time,
                color: _Colors.grayLight, size: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildNoteChips() {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: _notes.map((note) {
        final selected = _selectedNote == note;
        return GestureDetector(
          onTap: () {
            final newNote = selected ? '' : note;
            setState(() => _selectedNote = newNote);
            widget.onNoteChanged(newNote);
          },
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: BoxDecoration(
              color:
                  selected ? _Colors.brick.withAlpha(13) : Colors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: selected ? _Colors.brick : _Colors.divider,
                width: 2,
              ),
            ),
            child: Text(
              note,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: selected ? _Colors.brick : _Colors.grayText,
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildReminderToggle() {
    return Container(
      padding:
          const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('开启提醒',
                  style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: _Colors.grayText)),
              SizedBox(height: 2),
              Text('到时间自动通知您服药',
                  style: TextStyle(
                      fontSize: 14, color: _Colors.grayLight)),
            ],
          ),
          Switch(
            value: _reminderEnabled,
            activeTrackColor: _Colors.brick,
            onChanged: (v) {
              setState(() => _reminderEnabled = v);
              widget.onReminderToggle(v);
            },
          ),
        ],
      ),
    );
  }

  Widget _buildActionButtons() {
    return Row(
      children: [
        Expanded(
          child: OutlinedButton(
            onPressed: () => Navigator.pop(context),
            style: OutlinedButton.styleFrom(
              foregroundColor: _Colors.grayText,
              side: const BorderSide(color: _Colors.divider, width: 2),
              backgroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              padding: const EdgeInsets.symmetric(vertical: 16),
            ),
            child: const Text('取消',
                style: TextStyle(
                    fontSize: 17, fontWeight: FontWeight.bold)),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: ElevatedButton(
            onPressed: widget.onSave,
            style: ElevatedButton.styleFrom(
              backgroundColor: _Colors.brick,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              padding: const EdgeInsets.symmetric(vertical: 16),
              elevation: 4,
              shadowColor: _Colors.brick.withAlpha(77),
            ),
            child: Text(
              widget.isEditing ? '保存修改' : '保存',
              style: const TextStyle(
                  fontSize: 17, fontWeight: FontWeight.bold),
            ),
          ),
        ),
      ],
    );
  }
}

extension _PeriodDisplay on MedicinePeriod {
  String get displayName {
    switch (this) {
      case MedicinePeriod.morning:
        return '早晨';
      case MedicinePeriod.noon:
        return '中午';
      case MedicinePeriod.evening:
        return '晚上';
      case MedicinePeriod.night:
        return '睡前';
    }
  }
}
