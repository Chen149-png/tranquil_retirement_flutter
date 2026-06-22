import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../providers/health_provider.dart';
import '../../models/health_record.dart';
import '../../widgets/float_dropdown_filter.dart';

// ============ 颜色常量 ============
class _HColors {
  static const warmBg = Color(0xFFFFF9F0);
  static const warmCard = Color(0xFFFFF5E6);
  static const brick = Color(0xFFC45A1A);
  static const ink = Color(0xFF1A1A1A);
  static const inkSecondary = Color(0xFF333333);
  static const inkTertiary = Color(0xFF666666);
  static const alertRed = Color(0xFFB8321A);
  static const successGreen = Color(0xFF2D6A3E);
  static const warmBorder = Color(0xFFF0E0CC);
  static const white = Color(0xFFFFFFFF);
}

class HealthDataPage extends StatefulWidget {
  const HealthDataPage({super.key});

  @override
  State<HealthDataPage> createState() => _HealthDataPageState();
}

class _HealthDataPageState extends State<HealthDataPage> {
  String _selectedDateRange = '近7天';
  String _selectedType = '全部类型';

  final List<String> _dateRanges = ['近7天', '近14天', '近30天', '近3个月'];
  final List<String> _types = ['全部类型', '血压', '血糖', '心率', '体重'];

  int get _daysFilter {
    switch (_selectedDateRange) {
      case '近7天':
        return 7;
      case '近14天':
        return 14;
      case '近30天':
        return 30;
      case '近3个月':
        return 90;
      default:
        return 7;
    }
  }

  List<HealthRecord> _filterRecords(List<HealthRecord> all) {
    final cutoff = DateTime.now().subtract(Duration(days: _daysFilter));
    var filtered = all.where((r) => r.timestamp.isAfter(cutoff)).toList();

    if (_selectedType != '全部类型') {
      final typeMap = {
        '血压': HealthDataType.bloodPressure,
        '血糖': HealthDataType.bloodGlucose,
        '心率': HealthDataType.heartRate,
        '体重': HealthDataType.weight,
      };
      final type = typeMap[_selectedType];
      if (type != null) {
        filtered = filtered.where((r) => r.type == type).toList();
      }
    }
    return filtered;
  }

  @override
  Widget build(BuildContext context) {
    final healthProvider = context.watch<HealthProvider>();
    final allRecords = healthProvider.records;
    final filtered = _filterRecords(allRecords);

    final bpRecords =
        filtered.where((r) => r.type == HealthDataType.bloodPressure).toList();
    final bgRecords =
        filtered.where((r) => r.type == HealthDataType.bloodGlucose).toList();
    final hrRecords =
        filtered.where((r) => r.type == HealthDataType.heartRate).toList();
    final wtRecords =
        filtered.where((r) => r.type == HealthDataType.weight).toList();

    return Scaffold(
      backgroundColor: _HColors.warmBg,
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(),
            _buildFilterBar(),
            Expanded(
              child: filtered.isEmpty
                  ? _buildEmptyState()
                  : SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(height: 20),
                          // 趋势图表
                          if ((_selectedType == '全部类型' ||
                                  _selectedType == '血压') &&
                              bpRecords.isNotEmpty)
                            _buildChartSection(
                              title: '血压趋势',
                              icon: Icons.monitor_heart,
                              records: bpRecords,
                              chartType: _ChartType.bloodPressure,
                            ),
                          if ((_selectedType == '全部类型' ||
                                  _selectedType == '血糖') &&
                              bgRecords.isNotEmpty)
                            _buildChartSection(
                              title: '血糖趋势',
                              icon: Icons.water_drop,
                              records: bgRecords,
                              chartType: _ChartType.bloodGlucose,
                            ),
                          if ((_selectedType == '全部类型' ||
                                  _selectedType == '心率') &&
                              hrRecords.isNotEmpty)
                            _buildChartSection(
                              title: '心率趋势',
                              icon: Icons.favorite,
                              records: hrRecords,
                              chartType: _ChartType.heartRate,
                            ),
                          if ((_selectedType == '全部类型' ||
                                  _selectedType == '体重') &&
                              wtRecords.isNotEmpty)
                            _buildChartSection(
                              title: '体重趋势',
                              icon: Icons.monitor_weight,
                              records: wtRecords,
                              chartType: _ChartType.weight,
                            ),
                          const SizedBox(height: 16),

                          // 记录列表
                          if ((_selectedType == '全部类型' ||
                                  _selectedType == '血压') &&
                              bpRecords.isNotEmpty)
                            _buildSection(
                              title: '血压记录',
                              icon: Icons.monitor_heart,
                              records: bpRecords,
                              normalRange: '正常范围：90-140 / 60-90 mmHg',
                            ),
                          if ((_selectedType == '全部类型' ||
                                  _selectedType == '血糖') &&
                              bgRecords.isNotEmpty)
                            _buildSection(
                              title: '血糖记录',
                              icon: Icons.water_drop,
                              records: bgRecords,
                              normalRange: '正常范围：3.9-6.1 mmol/L（空腹）',
                            ),
                          if ((_selectedType == '全部类型' ||
                                  _selectedType == '心率') &&
                              hrRecords.isNotEmpty)
                            _buildSection(
                              title: '心率记录',
                              icon: Icons.favorite,
                              records: hrRecords,
                              normalRange: '正常范围：60-100 bpm（静息）',
                            ),
                          if ((_selectedType == '全部类型' ||
                                  _selectedType == '体重') &&
                              wtRecords.isNotEmpty)
                            _buildSection(
                              title: '体重记录',
                              icon: Icons.monitor_weight,
                              records: wtRecords,
                              normalRange: 'BMI 18.5-24.9 为正常范围',
                            ),
                          const SizedBox(height: 100),
                        ],
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.analytics_outlined,
              size: 80, color: _HColors.brick.withAlpha(77)),
          const SizedBox(height: 16),
          const Text(
            '暂无健康数据',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: _HColors.inkSecondary,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            '请先在健康中心录入数据',
            style: TextStyle(fontSize: 15, color: _HColors.inkTertiary),
          ),
        ],
      ),
    );
  }

  // ========== 顶部标题栏 ==========
  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.fromLTRB(4, 12, 20, 12),
      decoration: const BoxDecoration(color: _HColors.warmBg),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => Navigator.pop(context),
            child: Container(
              width: 44,
              height: 44,
              margin: const EdgeInsets.only(left: 12),
              decoration: BoxDecoration(
                color: _HColors.warmCard,
                borderRadius: BorderRadius.circular(22),
              ),
              child: const Icon(Icons.arrow_back_ios_new,
                  size: 20, color: _HColors.ink),
            ),
          ),
          const SizedBox(width: 12),
          const Expanded(
            child: Text(
              '全部健康数据',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w700,
                color: _HColors.ink,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ========== 筛选栏 ==========
  Widget _buildFilterBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      child: Row(
        children: [
          Expanded(
            child: FloatDropdownFilter(
              items: _dateRanges,
              selected: _selectedDateRange,
              onSelect: (val) => setState(() => _selectedDateRange = val),
              child: _buildDropdownTrigger(label: _selectedDateRange),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: FloatDropdownFilter(
              items: _types,
              selected: _selectedType,
              onSelect: (val) => setState(() => _selectedType = val),
              child: _buildDropdownTrigger(label: _selectedType),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDropdownTrigger({required String label}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: _HColors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _HColors.warmBorder, width: 1),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label,
              style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w500,
                  color: _HColors.inkSecondary)),
          const Icon(Icons.keyboard_arrow_down,
              size: 18, color: _HColors.inkTertiary),
        ],
      ),
    );
  }

  // ========== 趋势图表 ==========
  Widget _buildChartSection({
    required String title,
    required IconData icon,
    required List<HealthRecord> records,
    required _ChartType chartType,
  }) {
    // 按时间正序排列
    final sorted = List<HealthRecord>.from(records)
      ..sort((a, b) => a.timestamp.compareTo(b.timestamp));

    // 取最近 10 条做图表
    final chartData = sorted.length > 10
        ? sorted.sublist(sorted.length - 10)
        : sorted;

    if (chartData.length < 2) return const SizedBox.shrink();

    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _HColors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _HColors.warmBorder, width: 1),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(8),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: _HColors.brick.withAlpha(25),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, size: 18, color: _HColors.brick),
              ),
              const SizedBox(width: 8),
              Text(title,
                  style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: _HColors.ink)),
              const Spacer(),
              Text('${records.length}条',
                  style: const TextStyle(
                      fontSize: 13, color: _HColors.inkTertiary)),
            ],
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 180,
            child: _buildChart(chartData, chartType),
          ),
        ],
      ),
    );
  }

  Widget _buildChart(List<HealthRecord> data, _ChartType type) {
    switch (type) {
      case _ChartType.bloodPressure:
        return _buildBpChart(data);
      case _ChartType.bloodGlucose:
        return _buildSingleLineChart(
          data,
          (r) => r.bloodGlucose?.toDouble() ?? 0,
          Colors.blue,
          3.0,
          10.0,
        );
      case _ChartType.heartRate:
        return _buildSingleLineChart(
          data,
          (r) => r.heartRate?.toDouble() ?? 0,
          Colors.red,
          40.0,
          120.0,
        );
      case _ChartType.weight:
        return _buildSingleLineChart(
          data,
          (r) => r.weight?.toDouble() ?? 0,
          Colors.green,
          null,
          null,
        );
    }
  }

  Widget _buildBpChart(List<HealthRecord> data) {
    final systolicSpots = <FlSpot>[];
    final diastolicSpots = <FlSpot>[];

    for (int i = 0; i < data.length; i++) {
      systolicSpots.add(FlSpot(i.toDouble(), data[i].systolic?.toDouble() ?? 0));
      diastolicSpots.add(FlSpot(i.toDouble(), data[i].diastolic?.toDouble() ?? 0));
    }

    return LineChart(
      LineChartData(
        gridData: FlGridData(
          show: true,
          drawVerticalLine: false,
          horizontalInterval: 20,
          getDrawingHorizontalLine: (value) => FlLine(
            color: _HColors.warmBorder,
            strokeWidth: 1,
          ),
        ),
        titlesData: FlTitlesData(
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 36,
              getTitlesWidget: (value, meta) => Text(
                value.toInt().toString(),
                style: const TextStyle(fontSize: 10, color: _HColors.inkTertiary),
              ),
            ),
          ),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              interval: (data.length - 1).toDouble() / (data.length > 5 ? 4 : data.length - 1),
              getTitlesWidget: (value, meta) {
                final idx = value.toInt();
                if (idx < 0 || idx >= data.length) return const SizedBox.shrink();
                return Text(
                  DateFormat('M/d').format(data[idx].timestamp),
                  style: const TextStyle(fontSize: 10, color: _HColors.inkTertiary),
                );
              },
            ),
          ),
          topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
        ),
        borderData: FlBorderData(show: false),
        lineBarsData: [
          // 收缩压
          LineChartBarData(
            spots: systolicSpots,
            isCurved: true,
            color: Colors.red,
            barWidth: 2.5,
            dotData: FlDotData(
              show: true,
              getDotPainter: (s, p, b, i) => FlDotCirclePainter(
                radius: 3,
                color: Colors.red,
                strokeWidth: 1.5,
                strokeColor: Colors.white,
              ),
            ),
          ),
          // 舒张压
          LineChartBarData(
            spots: diastolicSpots,
            isCurved: true,
            color: Colors.blue,
            barWidth: 2.5,
            dotData: FlDotData(
              show: true,
              getDotPainter: (s, p, b, i) => FlDotCirclePainter(
                radius: 3,
                color: Colors.blue,
                strokeWidth: 1.5,
                strokeColor: Colors.white,
              ),
            ),
          ),
        ],
        lineTouchData: LineTouchData(
          touchTooltipData: LineTouchTooltipData(
            getTooltipItems: (spots) {
              return spots.map((spot) {
                final color = spot.barIndex == 0 ? Colors.red : Colors.blue;
                final label = spot.barIndex == 0 ? '收缩' : '舒张';
                return LineTooltipItem(
                  '$label: ${spot.y.toInt()}',
                  TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.bold),
                );
              }).toList();
            },
          ),
        ),
      ),
    );
  }

  Widget _buildSingleLineChart(
    List<HealthRecord> data,
    double Function(HealthRecord) valueGetter,
    Color lineColor,
    double? minY,
    double? maxY,
  ) {
    final spots = <FlSpot>[];
    for (int i = 0; i < data.length; i++) {
      spots.add(FlSpot(i.toDouble(), valueGetter(data[i])));
    }

    return LineChart(
      LineChartData(
        minY: minY,
        maxY: maxY,
        gridData: FlGridData(
          show: true,
          drawVerticalLine: false,
          getDrawingHorizontalLine: (value) => FlLine(
            color: _HColors.warmBorder,
            strokeWidth: 1,
          ),
        ),
        titlesData: FlTitlesData(
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 36,
              getTitlesWidget: (value, meta) => Text(
                value.toStringAsFixed(value % 1 == 0 ? 0 : 1),
                style: const TextStyle(fontSize: 10, color: _HColors.inkTertiary),
              ),
            ),
          ),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              interval: (data.length - 1).toDouble() / (data.length > 5 ? 4 : data.length - 1),
              getTitlesWidget: (value, meta) {
                final idx = value.toInt();
                if (idx < 0 || idx >= data.length) return const SizedBox.shrink();
                return Text(
                  DateFormat('M/d').format(data[idx].timestamp),
                  style: const TextStyle(fontSize: 10, color: _HColors.inkTertiary),
                );
              },
            ),
          ),
          topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
        ),
        borderData: FlBorderData(show: false),
        lineBarsData: [
          LineChartBarData(
            spots: spots,
            isCurved: true,
            color: lineColor,
            barWidth: 2.5,
            dotData: FlDotData(
              show: true,
              getDotPainter: (s, p, b, i) => FlDotCirclePainter(
                radius: 3,
                color: lineColor,
                strokeWidth: 1.5,
                strokeColor: Colors.white,
              ),
            ),
            belowBarData: BarAreaData(
              show: true,
              color: lineColor.withAlpha(20),
            ),
          ),
        ],
        lineTouchData: LineTouchData(
          touchTooltipData: LineTouchTooltipData(
            getTooltipItems: (spots) {
              return spots.map((spot) {
                return LineTooltipItem(
                  spot.y.toStringAsFixed(spot.y % 1 == 0 ? 0 : 1),
                  TextStyle(
                      color: lineColor,
                      fontSize: 12,
                      fontWeight: FontWeight.bold),
                );
              }).toList();
            },
          ),
        ),
      ),
    );
  }

  // ========== 记录列表区块 ==========
  Widget _buildSection({
    required String title,
    required IconData icon,
    required List<HealthRecord> records,
    required String normalRange,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: _HColors.brick.withAlpha(25),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, size: 20, color: _HColors.brick),
            ),
            const SizedBox(width: 10),
            Text(title,
                style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: _HColors.ink)),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: _HColors.warmCard,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text('${records.length}条',
                  style: const TextStyle(
                      fontSize: 13, color: _HColors.inkTertiary)),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(normalRange,
            style: const TextStyle(fontSize: 13, color: _HColors.inkTertiary)),
        const SizedBox(height: 12),
        ...records.map((r) => _buildRecordItem(r)),
        const SizedBox(height: 24),
      ],
    );
  }

  Widget _buildRecordItem(HealthRecord record) {
    final isAbnormal = !record.isNormal;
    final dateStr = DateFormat('M月d日 HH:mm').format(record.timestamp);

    String value;
    String? unit;
    switch (record.type) {
      case HealthDataType.bloodPressure:
        value = record.bloodPressureText;
        unit = 'mmHg';
        break;
      case HealthDataType.heartRate:
        value = '${record.heartRate}';
        unit = 'bpm';
        break;
      case HealthDataType.bloodGlucose:
        value = record.bloodGlucose?.toStringAsFixed(1) ?? '';
        unit = 'mmol/L';
        break;
      case HealthDataType.weight:
        value = record.weight?.toStringAsFixed(1) ?? '';
        unit = 'kg';
        break;
    }

    String? note = record.note;
    if (record.type == HealthDataType.bloodGlucose) {
      final mealNote = record.isFasting ? '空腹' : '餐后';
      note = note != null && note.isNotEmpty ? '$mealNote · $note' : mealNote;
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: _HColors.white,
        borderRadius: BorderRadius.circular(12),
        border: isAbnormal
            ? Border.all(color: _HColors.alertRed.withAlpha(77), width: 1.5)
            : Border.all(color: _HColors.warmBorder, width: 1),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(10),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 4,
            height: 44,
            decoration: BoxDecoration(
              color: isAbnormal ? _HColors.alertRed : _HColors.successGreen,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(dateStr,
                    style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: _HColors.inkSecondary)),
                if (note != null) ...[
                  const SizedBox(height: 2),
                  Text(note,
                      style: TextStyle(
                          fontSize: 12,
                          color: isAbnormal
                              ? _HColors.alertRed
                              : _HColors.inkTertiary)),
                ],
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(value,
                      style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                          color:
                              isAbnormal ? _HColors.alertRed : _HColors.ink)),
                  const SizedBox(width: 4),
                  Text(unit,
                      style: const TextStyle(
                          fontSize: 14, color: _HColors.inkTertiary)),
                ],
              ),
              const SizedBox(height: 2),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: isAbnormal
                      ? _HColors.alertRed.withAlpha(25)
                      : _HColors.successGreen.withAlpha(25),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  isAbnormal ? '异常' : '正常',
                  style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: isAbnormal
                          ? _HColors.alertRed
                          : _HColors.successGreen),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

enum _ChartType { bloodPressure, bloodGlucose, heartRate, weight }
