import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../providers/health_provider.dart';
import '../../models/health_record.dart';

class HealthRecordPage extends StatefulWidget {
  const HealthRecordPage({super.key});

  @override
  State<HealthRecordPage> createState() => _HealthRecordPageState();
}

class _HealthRecordPageState extends State<HealthRecordPage> {
  HealthDataType _currentType = HealthDataType.bloodPressure;
  DateTime _selectedTime = DateTime.now();

  // 血压
  final _systolicController = TextEditingController();
  final _diastolicController = TextEditingController();

  // 心率
  final _hrController = TextEditingController();

  // 血糖
  final _bgController = TextEditingController();
  bool _isFasting = true;

  // 体重
  final _wtController = TextEditingController();

  // 备注
  final _noteController = TextEditingController();

  @override
  void dispose() {
    _systolicController.dispose();
    _diastolicController.dispose();
    _hrController.dispose();
    _bgController.dispose();
    _wtController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  void _save() {
    HealthRecord record;

    switch (_currentType) {
      case HealthDataType.bloodPressure:
        final systolic = int.tryParse(_systolicController.text.trim());
        final diastolic = int.tryParse(_diastolicController.text.trim());
        if (systolic == null || diastolic == null) {
          _showSnack('请填写完整的血压数据');
          return;
        }
        record = HealthRecord(
          type: HealthDataType.bloodPressure,
          systolic: systolic,
          diastolic: diastolic,
          timestamp: _selectedTime,
          note: _noteController.text.trim().isEmpty
              ? null
              : _noteController.text.trim(),
        );
        break;

      case HealthDataType.heartRate:
        final hr = int.tryParse(_hrController.text.trim());
        if (hr == null) {
          _showSnack('请填写心率数据');
          return;
        }
        record = HealthRecord(
          type: HealthDataType.heartRate,
          heartRate: hr,
          timestamp: _selectedTime,
          note: _noteController.text.trim().isEmpty
              ? null
              : _noteController.text.trim(),
        );
        break;

      case HealthDataType.bloodGlucose:
        final bg = double.tryParse(_bgController.text.trim());
        if (bg == null) {
          _showSnack('请填写血糖数据');
          return;
        }
        record = HealthRecord(
          type: HealthDataType.bloodGlucose,
          bloodGlucose: bg,
          isFasting: _isFasting,
          timestamp: _selectedTime,
          note: _noteController.text.trim().isEmpty
              ? null
              : _noteController.text.trim(),
        );
        break;

      case HealthDataType.weight:
        final wt = double.tryParse(_wtController.text.trim());
        if (wt == null) {
          _showSnack('请填写体重数据');
          return;
        }
        record = HealthRecord(
          type: HealthDataType.weight,
          weight: wt,
          timestamp: _selectedTime,
          note: _noteController.text.trim().isEmpty
              ? null
              : _noteController.text.trim(),
        );
        break;
    }

    context.read<HealthProvider>().addRecord(record);
    Navigator.pop(context);
    _showSnack('保存成功');
  }

  void _showSnack(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('记录健康'),
        actions: [
          IconButton(
            icon: const Icon(Icons.check),
            onPressed: _save,
            tooltip: '保存',
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 日期选择
            _buildDatePicker(theme),
            const SizedBox(height: 20),

            // 类型 Tab
            _buildTypeTabs(theme),
            const SizedBox(height: 24),

            // 参考范围
            _buildReferenceRange(theme),
            const SizedBox(height: 20),

            // 数据输入区
            _buildInputArea(theme),
            const SizedBox(height: 24),

            // 测量时间
            _buildTimePicker(theme),
            const SizedBox(height: 24),

            // 备注
            _buildNoteField(theme),
            const SizedBox(height: 80),
          ],
        ),
      ),
      bottomNavigationBar: _buildBottomButton(theme),
    );
  }

  Widget _buildDatePicker(ThemeData theme) {
    final weekDay = DateFormat('EEEE', 'zh_CN').format(_selectedTime);
    final dateStr = DateFormat('yyyy年M月d日').format(_selectedTime);

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        IconButton(
          icon: const Icon(Icons.chevron_left, size: 28),
          onPressed: () {
            setState(() {
              _selectedTime = _selectedTime.subtract(const Duration(days: 1));
            });
          },
        ),
        Column(
          children: [
            Text(
              dateStr,
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              weekDay,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
        IconButton(
          icon: const Icon(Icons.chevron_right, size: 28),
          onPressed: () {
            setState(() {
              _selectedTime = _selectedTime.add(const Duration(days: 1));
            });
          },
        ),
      ],
    );
  }

  Widget _buildTypeTabs(ThemeData theme) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          _buildTab(HealthDataType.bloodPressure, '血压', Icons.monitor_heart),
          const SizedBox(width: 10),
          _buildTab(HealthDataType.heartRate, '心率', Icons.favorite),
          const SizedBox(width: 10),
          _buildTab(HealthDataType.bloodGlucose, '血糖', Icons.water_drop),
          const SizedBox(width: 10),
          _buildTab(HealthDataType.weight, '体重', Icons.monitor_weight),
        ],
      ),
    );
  }

  Widget _buildTab(HealthDataType type, String label, IconData icon) {
    final isActive = _currentType == type;
    return GestureDetector(
      onTap: () => setState(() => _currentType = type),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        decoration: BoxDecoration(
          color: isActive
              ? Theme.of(context).colorScheme.primary
              : Colors.transparent,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isActive
                ? Theme.of(context).colorScheme.primary
                : Theme.of(context).colorScheme.outline.withAlpha(80),
            width: 2,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 20,
              color: isActive ? Colors.white : Theme.of(context).colorScheme.onSurface,
            ),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: isActive ? Colors.white : Theme.of(context).colorScheme.onSurface,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildReferenceRange(ThemeData theme) {
    String title = '';
    String content = '';

    switch (_currentType) {
      case HealthDataType.bloodPressure:
        title = '正常范围参考';
        content = '收缩压 90-140 / 舒张压 60-90 mmHg';
        break;
      case HealthDataType.heartRate:
        title = '正常范围参考';
        content = '60-100 次/分钟';
        break;
      case HealthDataType.bloodGlucose:
        title = '正常范围参考';
        content = '餐前 3.9-6.1 / 餐后 <7.8 mmol/L';
        break;
      case HealthDataType.weight:
        // 显示上次记录
        final lastWeight = _getLastWeight();
        title = '上次记录';
        content = lastWeight != null
            ? '${lastWeight.weight!.toStringAsFixed(1)} kg · ${DateFormat('M月d日').format(lastWeight.timestamp)}'
            : '暂无记录';
        break;
    }

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Icon(Icons.info_outline,
              size: 20, color: theme.colorScheme.primary),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant)),
                const SizedBox(height: 4),
                Text(content,
                    style: theme.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.bold)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  HealthRecord? _getLastWeight() {
    final records = context.read<HealthProvider>().records;
    try {
      return records.firstWhere((r) => r.type == HealthDataType.weight);
    } catch (_) {
      return null;
    }
  }

  Widget _buildInputArea(ThemeData theme) {
    switch (_currentType) {
      case HealthDataType.bloodPressure:
        return _buildBpInput(theme);
      case HealthDataType.heartRate:
        return _buildHrInput(theme);
      case HealthDataType.bloodGlucose:
        return _buildBgInput(theme);
      case HealthDataType.weight:
        return _buildWtInput(theme);
    }
  }

  Widget _buildBpInput(ThemeData theme) {
    return Row(
      children: [
        Expanded(child: _buildNumberField('收缩压（高压）', '120', 'mmHg', _systolicController, theme)),
        const SizedBox(width: 16),
        Expanded(child: _buildNumberField('舒张压（低压）', '80', 'mmHg', _diastolicController, theme)),
      ],
    );
  }

  Widget _buildHrInput(ThemeData theme) {
    return _buildNumberField('心率', '72', '次/分钟', _hrController, theme);
  }

  Widget _buildBgInput(ThemeData theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // 餐前/餐后切换
        Row(
          children: [
            Expanded(
              child: GestureDetector(
                onTap: () => setState(() => _isFasting = true),
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  decoration: BoxDecoration(
                    color: _isFasting
                        ? theme.colorScheme.primary
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: _isFasting
                          ? theme.colorScheme.primary
                          : theme.colorScheme.outline.withAlpha(80),
                      width: 2,
                    ),
                  ),
                  child: Text(
                    '餐前',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: _isFasting
                          ? Colors.white
                          : theme.colorScheme.onSurface,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: GestureDetector(
                onTap: () => setState(() => _isFasting = false),
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  decoration: BoxDecoration(
                    color: !_isFasting
                        ? theme.colorScheme.primary
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: !_isFasting
                          ? theme.colorScheme.primary
                          : theme.colorScheme.outline.withAlpha(80),
                      width: 2,
                    ),
                  ),
                  child: Text(
                    '餐后',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: !_isFasting
                          ? Colors.white
                          : theme.colorScheme.onSurface,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        _buildNumberField('血糖值', '5.6', 'mmol/L', _bgController, theme,
            isDecimal: true),
      ],
    );
  }

  Widget _buildWtInput(ThemeData theme) {
    return _buildNumberField('体重', '65.0', 'kg', _wtController, theme,
        isDecimal: true);
  }

  Widget _buildNumberField(
    String label,
    String placeholder,
    String unit,
    TextEditingController controller,
    ThemeData theme, {
    bool isDecimal = false,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: theme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          height: 64,
          decoration: BoxDecoration(
            color: theme.colorScheme.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: theme.colorScheme.outline.withAlpha(60),
              width: 2,
            ),
          ),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: controller,
                  keyboardType:
                      isDecimal ? const TextInputType.numberWithOptions(decimal: true) : TextInputType.number,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                  decoration: InputDecoration(
                    hintText: placeholder,
                    hintStyle: TextStyle(
                      color: theme.colorScheme.onSurface.withAlpha(60),
                    ),
                    border: InputBorder.none,
                    contentPadding:
                        const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(right: 16),
                child: Text(
                  unit,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildTimePicker(ThemeData theme) {
    final timeStr = DateFormat('HH:mm').format(_selectedTime);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '测量时间',
          style: theme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        GestureDetector(
          onTap: () async {
            final time = await showTimePicker(
              context: context,
              initialTime: TimeOfDay.fromDateTime(_selectedTime),
            );
            if (time != null) {
              setState(() {
                _selectedTime = DateTime(
                  _selectedTime.year,
                  _selectedTime.month,
                  _selectedTime.day,
                  time.hour,
                  time.minute,
                );
              });
            }
          },
          child: Container(
            height: 56,
            padding: const EdgeInsets.symmetric(horizontal: 20),
            decoration: BoxDecoration(
              color: theme.colorScheme.surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: theme.colorScheme.outline.withAlpha(60),
                width: 2,
              ),
            ),
            child: Row(
              children: [
                Icon(Icons.access_time,
                    color: theme.colorScheme.onSurfaceVariant),
                const SizedBox(width: 12),
                Text(
                  timeStr,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const Spacer(),
                Icon(Icons.chevron_right,
                    color: theme.colorScheme.onSurfaceVariant),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildNoteField(ThemeData theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '备注（选填）',
          style: theme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: _noteController,
          maxLines: 3,
          decoration: InputDecoration(
            hintText: '例如：晨起空腹测量、服药后...',
            hintStyle: TextStyle(
              color: theme.colorScheme.onSurface.withAlpha(60),
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            contentPadding: const EdgeInsets.all(16),
          ),
        ),
      ],
    );
  }

  Widget _buildBottomButton(ThemeData theme) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: SizedBox(
          height: 56,
          child: FilledButton.icon(
            onPressed: _save,
            icon: const Icon(Icons.check),
            label: const Text(
              '保存记录',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            style: FilledButton.styleFrom(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
