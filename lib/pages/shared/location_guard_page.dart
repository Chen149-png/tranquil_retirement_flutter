import 'dart:io' show Platform;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../providers/location_provider.dart';

class LocationGuardPage extends StatefulWidget {
  const LocationGuardPage({super.key});

  @override
  State<LocationGuardPage> createState() => _LocationGuardPageState();
}

class _LocationGuardPageState extends State<LocationGuardPage> {
  bool _isLoading = false;
  String _statusText = '点击下方按钮获取当前位置';

  Future<void> _getCurrentLocation() async {
    setState(() {
      _isLoading = true;
      _statusText = '正在获取位置...';
    });

    final provider = context.read<LocationProvider>();
    final position = await provider.fetchCurrentLocation();

    if (!mounted) return;

    setState(() => _isLoading = false);

    if (position == null) {
      setState(() => _statusText = '获取位置失败，请检查权限设置');
      return;
    }

    final homeLoc = provider.homeLocation;
    if (homeLoc != null && provider.currentDistance != null) {
      final distance = provider.currentDistance!;
      if (provider.isInsideGeofence) {
        setState(() =>
            _statusText = '您在安全区域内（距家 ${distance.toStringAsFixed(0)} 米）');
      } else {
        setState(() =>
            _statusText = '您已离开安全区域！（距家 ${distance.toStringAsFixed(0)} 米）');
      }
    } else {
      setState(() => _statusText =
          '当前位置: ${position.latitude.toStringAsFixed(4)}, ${position.longitude.toStringAsFixed(4)}（未设置家庭地址）');
    }
  }

  Future<void> _navigateHome() async {
    final homeLoc = context.read<LocationProvider>().homeLocation;
    if (homeLoc == null) return;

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
  Widget build(BuildContext context) {
    final locationProvider = context.watch<LocationProvider>();
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('位置守护'),
        backgroundColor: Colors.blue.shade50,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            // 状态卡片
            _buildStatusCard(locationProvider, theme),
            const SizedBox(height: 20),

            // 实时监控状态
            if (locationProvider.isMonitoring)
              _buildMonitoringCard(locationProvider, theme),
            const SizedBox(height: 20),

            // 围栏半径设置
            if (locationProvider.hasHomeLocation)
              _buildRadiusConfig(locationProvider, theme),
            const SizedBox(height: 20),

            // 当前位置信息
            Text(_statusText,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyLarge),
            const SizedBox(height: 24),

            // 获取位置按钮
            SizedBox(
              width: double.infinity,
              height: 52,
              child: FilledButton.icon(
                onPressed: _isLoading ? null : _getCurrentLocation,
                icon: _isLoading
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                            strokeWidth: 2, color: Colors.white),
                      )
                    : const Icon(Icons.my_location),
                label: const Text('获取当前位置'),
              ),
            ),
            const SizedBox(height: 12),

            // 导航回家
            if (locationProvider.hasHomeLocation)
              SizedBox(
                width: double.infinity,
                height: 52,
                child: OutlinedButton.icon(
                  onPressed: _navigateHome,
                  icon: const Icon(Icons.navigation),
                  label: const Text('导航回家'),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusCard(LocationProvider provider, ThemeData theme) {
    return Card(
      color: provider.guardEnabled
          ? Colors.green.shade50
          : theme.colorScheme.surfaceContainerHighest,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Icon(
              provider.guardEnabled ? Icons.shield : Icons.shield_outlined,
              size: 48,
              color: provider.guardEnabled ? Colors.green : Colors.grey,
            ),
            const SizedBox(height: 12),
            Text(
              provider.guardEnabled ? '位置守护已开启' : '位置守护已关闭',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              '家庭地址: ${provider.homeAddress}',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium,
            ),
            const SizedBox(height: 16),
            // 守护开关
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  provider.guardEnabled ? '关闭守护' : '开启守护',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: provider.guardEnabled
                        ? Colors.orange.shade700
                        : Colors.green.shade700,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Switch(
                  value: provider.guardEnabled,
                  activeThumbColor: Colors.green,
                  onChanged: (val) {
                    if (val && !provider.hasHomeLocation) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('请先设置家庭地址')),
                      );
                      return;
                    }
                    provider.toggleGuard(val);
                  },
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMonitoringCard(LocationProvider provider, ThemeData theme) {
    final distance = provider.currentDistance;
    final isInside = provider.isInsideGeofence;
    final lastCheck = provider.lastCheckTime;

    return Card(
      color: isInside ? Colors.blue.shade50 : Colors.orange.shade50,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            // 监控状态指示
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 12,
                  height: 12,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: isInside ? Colors.green : Colors.orange,
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  isInside ? '在安全区域内' : '已离开安全区域',
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: isInside ? Colors.green.shade700 : Colors.orange.shade700,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // 距离显示
            if (distance != null) ...[
              Text(
                distance.toStringAsFixed(0),
                style: theme.textTheme.displaySmall?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: isInside ? Colors.green.shade700 : Colors.orange.shade700,
                ),
              ),
              Text(
                '米（距家）',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 8),
              // 进度条显示距离占比
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: (distance / provider.guardRadius).clamp(0.0, 1.0),
                  minHeight: 8,
                  backgroundColor: Colors.grey.shade200,
                  valueColor: AlwaysStoppedAnimation<Color>(
                    isInside ? Colors.green : Colors.orange,
                  ),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '围栏半径: ${provider.guardRadius} 米',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ] else
              Text(
                '等待位置数据...',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),

            // 上次检查时间
            if (lastCheck != null) ...[
              const SizedBox(height: 8),
              Text(
                '上次更新: ${lastCheck.hour.toString().padLeft(2, '0')}:${lastCheck.minute.toString().padLeft(2, '0')}:${lastCheck.second.toString().padLeft(2, '0')}',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildRadiusConfig(LocationProvider provider, ThemeData theme) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.settings,
                    size: 20, color: theme.colorScheme.primary),
                const SizedBox(width: 8),
                Text(
                  '围栏半径设置',
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const Spacer(),
                Text(
                  '${provider.guardRadius} 米',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: theme.colorScheme.primary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Slider(
              value: provider.guardRadius.toDouble(),
              min: 100,
              max: 2000,
              divisions: 19,
              label: '${provider.guardRadius} 米',
              onChanged: (val) {
                provider.updateRadius(val.round());
              },
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('100米',
                    style: theme.textTheme.bodySmall
                        ?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
                Text('1000米',
                    style: theme.textTheme.bodySmall
                        ?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
                Text('2000米',
                    style: theme.textTheme.bodySmall
                        ?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
