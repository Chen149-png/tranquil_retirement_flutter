import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../providers/health_provider.dart';
import '../../models/health_record.dart';
import '../shared/health_record_page.dart';
import 'health_data_page.dart';

class ElderHealthTab extends StatefulWidget {
  const ElderHealthTab({super.key});

  @override
  State<ElderHealthTab> createState() => _ElderHealthTabState();
}

class _ElderHealthTabState extends State<ElderHealthTab> {
  HealthDataType? _filterType; // null = 全部

  @override
  Widget build(BuildContext context) {
    final healthProvider = context.watch<HealthProvider>();
    final allRecords = healthProvider.records;
    final records = _filterType != null
        ? allRecords.where((r) => r.type == _filterType).toList()
        : allRecords;
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('健康中心'),
        backgroundColor: theme.colorScheme.primaryContainer,
        actions: [
          if (allRecords.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.analytics_outlined),
              tooltip: '趋势图表',
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const HealthDataPage()),
                );
              },
            ),
        ],
      ),
      body: allRecords.isEmpty
          ? _buildEmptyState(theme)
          : Column(
              children: [
                // 类型筛选栏
                _buildFilterBar(theme),
                // 记录列表
                Expanded(
                  child: records.isEmpty
                      ? Center(
                          child: Text(
                            '暂无${_typeName(_filterType!)}记录',
                            style: theme.textTheme.bodyLarge?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.all(16),
                          itemCount: records.length + 1,
                          itemBuilder: (context, index) {
                            if (index == 0) {
                              return _buildSummaryCard(context, allRecords);
                            }
                            final record = records[index - 1];
                            return _buildRecordCard(context, record);
                          },
                        ),
                ),
              ],
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const HealthRecordPage()),
          );
        },
        icon: const Icon(Icons.add),
        label: const Text('记录健康数据'),
      ),
    );
  }

  Widget _buildFilterBar(ThemeData theme) {
    final types = [
      null,
      HealthDataType.bloodPressure,
      HealthDataType.heartRate,
      HealthDataType.bloodGlucose,
      HealthDataType.weight,
    ];
    final labels = ['全部', '血压', '心率', '血糖', '体重'];

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: List.generate(types.length, (i) {
          final isActive = _filterType == types[i];
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: FilterChip(
              label: Text(labels[i]),
              selected: isActive,
              onSelected: (_) =>
                  setState(() => _filterType = types[i]),
              selectedColor: theme.colorScheme.primaryContainer,
              labelStyle: TextStyle(
                color: isActive
                    ? theme.colorScheme.primary
                    : theme.colorScheme.onSurface,
                fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
              ),
            ),
          );
        }),
      ),
    );
  }

  Widget _buildEmptyState(ThemeData theme) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.favorite_border,
              size: 80, color: theme.colorScheme.primary.withAlpha(77)),
          const SizedBox(height: 16),
          Text(
            '暂无健康记录',
            style: theme.textTheme.titleMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '点击下方按钮开始记录',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryCard(BuildContext context, List<HealthRecord> records) {
    final theme = Theme.of(context);
    if (records.isEmpty) return const SizedBox.shrink();

    // 最近的血压
    HealthRecord? latestBp;
    try {
      latestBp =
          records.firstWhere((r) => r.type == HealthDataType.bloodPressure);
    } catch (_) {}

    // 平均心率
    final hrRecords = records
        .where((r) => r.type == HealthDataType.heartRate && r.heartRate != null);
    final avgHr = hrRecords.isNotEmpty
        ? hrRecords.map((r) => r.heartRate!).reduce((a, b) => a + b) ~/
            hrRecords.length
        : null;

    // 最近血糖
    HealthRecord? latestBg;
    try {
      latestBg =
          records.firstWhere((r) => r.type == HealthDataType.bloodGlucose);
    } catch (_) {}

    // 最近体重
    HealthRecord? latestWt;
    try {
      latestWt = records.firstWhere((r) => r.type == HealthDataType.weight);
    } catch (_) {}

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      color: theme.colorScheme.primaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text('健康概览',
                    style: theme.textTheme.titleMedium
                        ?.copyWith(fontWeight: FontWeight.bold)),
                const Spacer(),
                if (records.length >= 2)
                  GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) => const HealthDataPage()),
                      );
                    },
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text('查看趋势',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.primary,
                              fontWeight: FontWeight.bold,
                            )),
                        Icon(Icons.chevron_right,
                            size: 16, color: theme.colorScheme.primary),
                      ],
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildStatItem(
                  Icons.monitor_heart,
                  '血压',
                  latestBp?.bloodPressureText ?? '--',
                  _getTrend(records, HealthDataType.bloodPressure),
                  theme,
                ),
                _buildStatItem(
                  Icons.favorite,
                  '心率',
                  avgHr != null ? '$avgHr bpm' : '--',
                  _getTrend(records, HealthDataType.heartRate),
                  theme,
                ),
                _buildStatItem(
                  Icons.water_drop,
                  '血糖',
                  latestBg != null
                      ? latestBg.bloodGlucose!.toStringAsFixed(1)
                      : '--',
                  _getTrend(records, HealthDataType.bloodGlucose),
                  theme,
                ),
                _buildStatItem(
                  Icons.monitor_weight,
                  '体重',
                  latestWt != null
                      ? '${latestWt.weight!.toStringAsFixed(1)} kg'
                      : '--',
                  _getTrend(records, HealthDataType.weight),
                  theme,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  /// 计算趋势：比较最近两条记录
  _Trend _getTrend(List<HealthRecord> records, HealthDataType type) {
    final typed = records.where((r) => r.type == type).toList();
    if (typed.length < 2) return _Trend.stable;

    final latest = typed[0];
    final previous = typed[1];

    double latestVal, prevVal;
    switch (type) {
      case HealthDataType.bloodPressure:
        latestVal = (latest.systolic ?? 0).toDouble();
        prevVal = (previous.systolic ?? 0).toDouble();
        break;
      case HealthDataType.heartRate:
        latestVal = (latest.heartRate ?? 0).toDouble();
        prevVal = (previous.heartRate ?? 0).toDouble();
        break;
      case HealthDataType.bloodGlucose:
        latestVal = latest.bloodGlucose ?? 0;
        prevVal = previous.bloodGlucose ?? 0;
        break;
      case HealthDataType.weight:
        latestVal = latest.weight ?? 0;
        prevVal = previous.weight ?? 0;
        break;
    }

    if (latestVal > prevVal * 1.05) return _Trend.up;
    if (latestVal < prevVal * 0.95) return _Trend.down;
    return _Trend.stable;
  }

  Widget _buildStatItem(
    IconData icon,
    String label,
    String value,
    _Trend trend,
    ThemeData theme,
  ) {
    IconData? trendIcon;
    Color? trendColor;
    switch (trend) {
      case _Trend.up:
        trendIcon = Icons.trending_up;
        trendColor = Colors.orange;
        break;
      case _Trend.down:
        trendIcon = Icons.trending_down;
        trendColor = Colors.blue;
        break;
      case _Trend.stable:
        break;
    }

    return Column(
      children: [
        Icon(icon, size: 24, color: theme.colorScheme.primary),
        const SizedBox(height: 6),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(value,
                style: theme.textTheme.titleSmall
                    ?.copyWith(fontWeight: FontWeight.bold)),
            if (trendIcon != null) ...[
              const SizedBox(width: 2),
              Icon(trendIcon, size: 14, color: trendColor),
            ],
          ],
        ),
        Text(label, style: theme.textTheme.bodySmall),
      ],
    );
  }

  Widget _buildRecordCard(BuildContext context, HealthRecord record) {
    final theme = Theme.of(context);
    final dateStr = DateFormat('M月d日 HH:mm').format(record.timestamp);

    IconData icon;
    Color color;
    String title;
    String value;
    String? subtitle;

    switch (record.type) {
      case HealthDataType.bloodPressure:
        icon = Icons.monitor_heart;
        color = Colors.red;
        title = '血压';
        value = record.bloodPressureText;
        break;
      case HealthDataType.heartRate:
        icon = Icons.favorite;
        color = Colors.red;
        title = '心率';
        value = '${record.heartRate} bpm';
        break;
      case HealthDataType.bloodGlucose:
        icon = Icons.water_drop;
        color = Colors.blue;
        title = '血糖';
        value = '${record.bloodGlucose?.toStringAsFixed(1)} mmol/L';
        subtitle = record.isFasting ? '餐前' : '餐后';
        break;
      case HealthDataType.weight:
        icon = Icons.monitor_weight;
        color = Colors.green;
        title = '体重';
        value = '${record.weight?.toStringAsFixed(1)} kg';
        break;
    }

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: color.withAlpha(26),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: color, size: 24),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text('$title: $value',
                          style: theme.textTheme.titleSmall),
                      const SizedBox(width: 8),
                      if (record.note != null && record.note!.isNotEmpty)
                        Icon(Icons.notes,
                            size: 14,
                            color: theme.colorScheme.onSurfaceVariant),
                      const Spacer(),
                      _buildStatusBadge(record.isNormal, theme),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      if (subtitle != null) ...[
                        Text(subtitle,
                            style: theme.textTheme.bodySmall?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant)),
                        const SizedBox(width: 8),
                      ],
                      Text(dateStr,
                          style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant)),
                    ],
                  ),
                ],
              ),
            ),
            IconButton(
              icon: const Icon(Icons.delete_outline, color: Colors.grey),
              onPressed: () {
                final idx =
                    context.read<HealthProvider>().records.indexOf(record);
                context.read<HealthProvider>().deleteRecord(idx);
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusBadge(bool isNormal, ThemeData theme) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: isNormal
            ? Colors.green.withAlpha(20)
            : Colors.orange.withAlpha(20),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        isNormal ? '正常' : '偏高',
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.bold,
          color: isNormal ? Colors.green.shade700 : Colors.orange.shade700,
        ),
      ),
    );
  }
}

enum _Trend { up, down, stable }

String _typeName(HealthDataType type) {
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
