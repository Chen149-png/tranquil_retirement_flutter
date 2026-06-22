import 'dart:async';
import 'package:flutter/material.dart';
import '../../services/weather_service.dart';
import '../shared/emergency_page.dart';
import '../shared/medicine_remind_page.dart';
import '../shared/family_voice_page.dart';
import '../shared/location_guard_page.dart';
import 'weather_detail_page.dart';

// ============ 颜色常量 ============
class _C {
  static const cream = Color(0xFFFFF9F0);
  static const creamTop = Color(0xFFFFF5E6);
  static const ink = Color(0xFF000000);
  static const brick = Color(0xFFC45A1A);
  static const graphite = Color(0xFF333333);
  static const border = Color(0xFFEEEEEE);
  static const white = Color(0xFFFFFFFF);
  static const grey99 = Color(0xFF999999);
}

class ElderHomeTab extends StatefulWidget {
  const ElderHomeTab({super.key});

  @override
  State<ElderHomeTab> createState() => _ElderHomeTabState();
}

class _ElderHomeTabState extends State<ElderHomeTab> {
  late Timer _timer;
  String _timeStr = '';
  String _dateStr = '';
  CaiyunRealtime? _weather;

  @override
  void initState() {
    super.initState();
    _updateTime();
    _timer = Timer.periodic(const Duration(seconds: 30), (_) => _updateTime());
    _fetchWeather();
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  void _updateTime() {
    final now = DateTime.now();
    final hours = now.hour.toString().padLeft(2, '0');
    final minutes = now.minute.toString().padLeft(2, '0');
    final weekdays = ['星期日', '星期一', '星期二', '星期三', '星期四', '星期五', '星期六'];
    setState(() {
      _timeStr = '$hours:$minutes';
      _dateStr = '${now.month}月${now.day}日 ${weekdays[now.weekday % 7]}';
    });
  }

  Future<void> _fetchWeather() async {
    final weather = await WeatherService.getCurrentWeather();
    if (mounted) {
      setState(() => _weather = weather);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _C.cream,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildTopBar(),
              _buildTimeWeatherSection(),
              _buildFunctionGrid(),
              _buildToolBar(),
              _buildNewsCard(),
              const SizedBox(height: 120),
            ],
          ),
        ),
      ),
    );
  }

  // ========== 顶部栏 ==========
  Widget _buildTopBar() {
    return Container(
      height: 48,
      color: _C.creamTop,
      child: Center(
        child: const Text(
          '颐养知行',
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w900,
            color: _C.brick,
            letterSpacing: 2,
          ),
        ),
      ),
    );
  }

  // ========== 时间天气区域 ==========
  Widget _buildTimeWeatherSection() {
    final w = _weather;

    return Column(
      children: [
        // 大字时间
        Center(
          child: Padding(
            padding: const EdgeInsets.only(top: 24),
            child: Column(
              children: [
                Text(
                  _timeStr,
                  style: const TextStyle(
                    fontSize: 52,
                    fontWeight: FontWeight.w900,
                    color: _C.ink,
                    height: 1,
                    letterSpacing: -1,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  _dateStr,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w500,
                    color: _C.graphite,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 20),

        // 全宽天气卡片
        GestureDetector(
          onTap: w == null ? _fetchWeather : null,
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 20),
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
            decoration: BoxDecoration(
              color: _C.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withAlpha(12),
                  blurRadius: 12,
                  offset: const Offset(0, 2),
                ),
              ],
              border: Border.all(color: _C.border),
            ),
            child: w == null
                ? Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.cloud_download, size: 18, color: _C.grey99),
                      const SizedBox(width: 8),
                      const Text('点击加载天气', style: TextStyle(fontSize: 15, color: _C.grey99)),
                    ],
                  )
                : Column(
                    children: [
                      // 第一行：图标 + 温度 + 天气 + 预警
                      Row(
                        children: [
                          Container(
                            width: 48,
                            height: 48,
                            decoration: BoxDecoration(
                              color: _weatherIconBg(w),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Icon(_weatherIcon(w), size: 28, color: _weatherIconColor(w)),
                          ),
                          const SizedBox(width: 14),
                          Text(
                            '${w.temperature.round()}°',
                            style: const TextStyle(fontSize: 40, fontWeight: FontWeight.w900, color: _C.ink, height: 1),
                          ),
                          const SizedBox(width: 10),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(w.skyconText, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: _C.graphite)),
                              const SizedBox(height: 2),
                              Text('AQI ${w.aqi} ${w.aqiText}', style: const TextStyle(fontSize: 12, color: _C.grey99)),
                            ],
                          ),
                          const Spacer(),
                          GestureDetector(
                            onTap: () => Navigator.push(context,
                                MaterialPageRoute(builder: (_) => const WeatherDetailPage())),
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                              decoration: BoxDecoration(
                                color: _C.brick.withAlpha(15),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    '详情',
                                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: _C.brick),
                                  ),
                                  Icon(Icons.chevron_right, size: 16, color: _C.brick),
                                ],
                              ),
                            ),
                          ),
                          if (w.hasWarning) ...[
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: const Color(0xFFFFF3E0),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(Icons.warning_amber_rounded, size: 13, color: Color(0xFFE65100)),
                                  const SizedBox(width: 4),
                                  Text(w.warningLabel, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: Color(0xFFE65100))),
                                ],
                              ),
                            ),
                          ],
                        ],
                      ),

                      // 第二行：湿度 | 风速 | 能见度 | 空气质量
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          _weatherInfoChip(Icons.water_drop, '${w.humidity.round()}%', '湿度'),
                          _weatherInfoChip(Icons.air, '${w.windSpeed.toStringAsFixed(1)}km/h', '风速'),
                          _weatherInfoChip(Icons.visibility, '${w.visibility.toStringAsFixed(1)}km', '能见度'),
                          _weatherInfoChip(Icons.spa, w.aqiText, '空气'),
                        ],
                      ),

                      // 第三行：关怀提示
                      const SizedBox(height: 14),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFF8F0),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Row(
                          children: [
                            Text(_weatherEmoji(w), style: const TextStyle(fontSize: 18)),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                '${_weatherTitle(w)} · ${w.careTip}',
                                style: const TextStyle(fontSize: 14, color: _C.graphite, height: 1.5),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
          ),
        ),
      ],
    );
  }

  // ========== 天气辅助方法 ==========
  Widget _weatherInfoChip(IconData icon, String value, String label) {
    return Expanded(
      child: Column(
        children: [
          Icon(icon, size: 18, color: _C.brick.withAlpha(180)),
          const SizedBox(height: 4),
          Text(value, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: _C.ink)),
          const SizedBox(height: 2),
          Text(label, style: const TextStyle(fontSize: 11, color: _C.grey99)),
        ],
      ),
    );
  }

  IconData _weatherIcon(CaiyunRealtime? w) {
    if (w == null) return Icons.cloud;
    final s = w.skycon;
    if (s.contains('CLEAR')) return Icons.wb_sunny;
    if (s.contains('PARTLY_CLOUDY')) return Icons.cloud_queue;
    if (s.contains('CLOUDY')) return Icons.cloud;
    if (s.contains('RAIN')) return Icons.grain;
    if (s.contains('SNOW')) return Icons.ac_unit;
    if (s.contains('FOG') || s.contains('HAZE')) return Icons.foggy;
    if (s.contains('SAND')) return Icons.air;
    if (s.contains('WIND')) return Icons.air;
    return Icons.cloud;
  }

  Color _weatherIconBg(CaiyunRealtime? w) {
    if (w == null) return const Color(0xFFE8F4FD);
    final s = w.skycon;
    if (s.contains('CLEAR')) return const Color(0xFFFFF8E1);
    if (s.contains('RAIN')) return const Color(0xFFE3F2FD);
    if (s.contains('SNOW')) return const Color(0xFFE8EAF6);
    return const Color(0xFFE8F4FD);
  }

  Color _weatherIconColor(CaiyunRealtime? w) {
    if (w == null) return const Color(0xFF4A90D9);
    final s = w.skycon;
    if (s.contains('CLEAR')) return const Color(0xFFF9A825);
    if (s.contains('RAIN')) return const Color(0xFF1565C0);
    if (s.contains('SNOW')) return const Color(0xFF5C6BC0);
    return const Color(0xFF4A90D9);
  }

  String _weatherEmoji(CaiyunRealtime w) {
    final s = w.skycon;
    if (s.contains('CLEAR')) return '☀️';
    if (s.contains('PARTLY_CLOUDY')) return '⛅';
    if (s.contains('CLOUDY')) return '☁️';
    if (s.contains('RAIN')) return '🌧️';
    if (s.contains('SNOW')) return '❄️';
    if (s.contains('FOG')) return '🌫️';
    if (s.contains('WIND')) return '💨';
    return '🌤️';
  }

  String _weatherTitle(CaiyunRealtime w) {
    if (w.temperature < 10) return '今日降温，注意添衣';
    if (w.temperature > 35) return '今日高温，注意防暑';
    if (w.hasPrecipitation) return '今日${w.skyconText}，出行注意';
    if (w.aqi > 100) return '空气质量需关注';
    return '今日天气不错';
  }

  // ========== 2x3 功能网格 ==========
  Widget _buildFunctionGrid() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            '常用功能',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w900,
              color: _C.ink,
            ),
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 12,
            runSpacing: 16,
            children: [
              _funcBtn(
                label: '紧急求助',
                color: const Color(0xFFDC2626),
                icon: Icons.warning_amber_rounded,
                badge: 'SOS',
                onTap: () => Navigator.push(context,
                    MaterialPageRoute(builder: (_) => const EmergencyPage())),
              ),
              _funcBtn(
                label: '位置守护',
                color: const Color(0xFF2563EB),
                icon: Icons.location_on,
                onTap: () => Navigator.push(context,
                    MaterialPageRoute(builder: (_) => const LocationGuardPage())),
              ),
              _funcBtn(
                label: '亲情通话',
                color: const Color(0xFF059669),
                icon: Icons.phone,
                onTap: () => Navigator.push(context,
                    MaterialPageRoute(builder: (_) => const FamilyVoicePage())),
              ),
              _funcBtn(
                label: '用药提醒',
                color: const Color(0xFFEA580C),
                icon: Icons.medication,
                badge: '2',
                onTap: () => Navigator.push(context,
                    MaterialPageRoute(builder: (_) => const MedicineRemindPage())),
              ),
              _funcBtn(
                label: '健康速览',
                color: const Color(0xFF7C3AED),
                icon: Icons.show_chart,
                onTap: () {},
              ),
              _funcBtn(
                label: '社区通知',
                color: const Color(0xFF4B5563),
                icon: Icons.notifications_active,
                onTap: () {},
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _funcBtn({
    required String label,
    required Color color,
    required IconData icon,
    String? badge,
    required VoidCallback onTap,
  }) {
    final screenWidth = MediaQuery.of(context).size.width;
    final btnWidth = (screenWidth - 52) / 2;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: btnWidth,
        height: 120,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: color.withAlpha(64),
              blurRadius: 20,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Stack(
          children: [
            if (badge != null)
              Positioned(
                top: 8,
                right: 8,
                child: Container(
                  width: 24,
                  height: 24,
                  decoration: BoxDecoration(
                    color: Colors.white.withAlpha(51),
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: Text(
                      badge,
                      style: const TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w900,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ),
            Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(icon, size: 36, color: Colors.white),
                  const SizedBox(height: 8),
                  Text(
                    label,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ========== 横向工具条 ==========
  Widget _buildToolBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            '实用工具',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w900,
              color: _C.ink,
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 90,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: [
                _toolCard(
                  icon: Icons.zoom_in,
                  iconBg: const Color(0xFFFEF3C7),
                  iconColor: const Color(0xFFD97706),
                  title: '放大照明',
                  subtitle: '看药盒小票',
                ),
                const SizedBox(width: 12),
                _toolCard(
                  icon: Icons.calculate,
                  iconBg: const Color(0xFFDBEAFE),
                  iconColor: const Color(0xFF2563EB),
                  title: '语音计算器',
                  subtitle: '买菜缴费算账',
                ),
                const SizedBox(width: 12),
                _toolCard(
                  icon: Icons.volume_up,
                  iconBg: const Color(0xFFD1FAE5),
                  iconColor: const Color(0xFF059669),
                  title: '语音朗读',
                  subtitle: '读新闻通知',
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _toolCard({
    required IconData icon,
    required Color iconBg,
    required Color iconColor,
    required String title,
    required String subtitle,
  }) {
    return GestureDetector(
      onTap: () {},
      child: Container(
        width: 160,
        height: 90,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: _C.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: _C.border),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withAlpha(15),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: iconBg,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, size: 24, color: iconColor),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: _C.ink,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      fontSize: 12,
                      color: _C.grey99,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ========== 反诈资讯卡片 ==========
  Widget _buildNewsCard() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      child: Container(
        decoration: BoxDecoration(
          color: _C.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: _C.border),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withAlpha(15),
              blurRadius: 16,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: const Color(0xFFFEF2F2),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Center(
                      child: Text('⚠️', style: TextStyle(fontSize: 20)),
                    ),
                  ),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '陌生来电称"孙子出事需转账"，已有多位老人被骗！',
                          style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w700,
                            color: _C.ink,
                            height: 1.4,
                          ),
                        ),
                        SizedBox(height: 8),
                        Text(
                          '今日案例：王大爷接到自称"孙子"电话，称打架需赔8万。幸被邻居提醒，及时报警。请牢记：涉及转账，先给子女打电话确认！',
                          style: TextStyle(
                            fontSize: 14,
                            color: _C.graphite,
                            height: 1.6,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: _newsActionBtn(
                      icon: Icons.volume_up,
                      label: '语音朗读',
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _newsActionBtn(
                      icon: Icons.people,
                      label: '同步子女',
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _newsActionBtn({required IconData icon, required String label}) {
    return GestureDetector(
      onTap: () {},
      child: Container(
        height: 44,
        decoration: BoxDecoration(
          color: const Color(0xFFF3F4F6),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 18, color: const Color(0xFF4B5563)),
            const SizedBox(width: 8),
            Text(
              label,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: Color(0xFF4B5563),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
