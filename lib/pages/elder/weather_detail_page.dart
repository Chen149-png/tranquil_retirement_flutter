import 'dart:async';
import 'package:flutter/material.dart';
import '../../services/weather_service.dart';

// ============ 颜色常量（与设计稿一致）============
class _C {
  static const warm50 = Color(0xFFFDF8F3);
  static const warm100 = Color(0xFFF5EDE3);
  static const warm200 = Color(0xFFE8D5C4);
  static const warm400 = Color(0xFFC49A6C);
  static const warm600 = Color(0xFFA06D3A);
  static const ink900 = Color(0xFF1A1410);
  static const ink800 = Color(0xFF2D2420);
  static const ink700 = Color(0xFF4A3F38);
  static const ink600 = Color(0xFF6B5E54);
  static const ink500 = Color(0xFF8B7E74);
  static const orange = Color(0xFFC75B2A);
  static const red = Color(0xFFB83232);
  static const green = Color(0xFF2D6B4F);
  static const blue = Color(0xFF2E5A7E);
  static const blueLight = Color(0xFF4A7FA8);
  static const white = Color(0xFFFFFFFF);
}

class WeatherDetailPage extends StatefulWidget {
  const WeatherDetailPage({super.key});

  @override
  State<WeatherDetailPage> createState() => _WeatherDetailPageState();
}

class _WeatherDetailPageState extends State<WeatherDetailPage> {
  CaiyunRealtime? _weather;
  CaiyunHourly? _hourly;
  CaiyunDaily? _daily;
  String _updateTime = '';

  @override
  void initState() {
    super.initState();
    _fetchAll();
  }

  Future<void> _fetchAll() async {
    final now = DateTime.now();
    _updateTime = '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}';

    // 实时天气必须成功，hourly/daily 允许失败
    final weather = await WeatherService.getCurrentWeather();
    if (mounted) {
      setState(() => _weather = weather);
    }

    // 并行请求 hourly + daily，失败不影响
    final results = await Future.wait([
      WeatherService.getHourlyForecast().catchError((_) => null),
      WeatherService.getDailyForecast().catchError((_) => null),
    ]);

    if (mounted) {
      setState(() {
        _hourly = results[0] as CaiyunHourly?;
        _daily = results[1] as CaiyunDaily?;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final w = _weather;
    return Scaffold(
      backgroundColor: _C.warm50,
      appBar: AppBar(
        title: const Text('天气详情', style: TextStyle(fontWeight: FontWeight.w700, color: _C.ink900)),
        backgroundColor: _C.warm50,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: _C.ink800, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: _C.ink800, size: 22),
            onPressed: _fetchAll,
          ),
        ],
      ),
      body: w == null
          ? const Center(child: CircularProgressIndicator(color: _C.orange))
          : SingleChildScrollView(
              padding: const EdgeInsets.only(top: 8),
              child: Column(
                children: [
                  // ① Weather Hero
                  _buildWeatherHero(w),
                  const SizedBox(height: 24),

                  // ⑥ Care Tip Banner（预警时显示）
                  if (w.hasWarning) ...[
                    _buildWarningBanner(w),
                    const SizedBox(height: 24),
                  ],

                  // ② Real-time Data Grid
                  _buildSectionTitle('实时数据', Icons.bar_chart_rounded),
                  const SizedBox(height: 12),
                  _buildDataGrid(w),

                  // ③ Hourly Forecast
                  if (_hourly != null && _hourly!.hours.isNotEmpty) ...[
                    const SizedBox(height: 24),
                    _buildSectionHeader('逐小时预报', '未来24小时'),
                    const SizedBox(height: 12),
                    _buildHourlyForecast(_hourly!),
                  ],

                  // ④ 7-Day Forecast
                  if (_daily != null && _daily!.days.isNotEmpty) ...[
                    const SizedBox(height: 24),
                    _buildSectionTitle('7日天气预报', Icons.calendar_month_rounded),
                    const SizedBox(height: 12),
                    _buildDailyForecast(_daily!),
                  ],

                  // ⑤ Life Index
                  const SizedBox(height: 24),
                  _buildSectionTitle('生活指数', Icons.favorite_border_rounded),
                  const SizedBox(height: 12),
                  _buildLifeIndex(w),

                  const SizedBox(height: 32),
                ],
              ),
            ),
    );
  }

  // ========== ① Weather Hero ==========
  Widget _buildWeatherHero(CaiyunRealtime w) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [_C.blue, _C.blueLight],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(24),
        ),
        child: Stack(
          children: [
            // 装饰圆形
            Positioned(
              top: -40,
              right: -40,
              child: Container(
                width: 160,
                height: 160,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: _C.white.withAlpha(25),
                ),
              ),
            ),
            Positioned(
              bottom: -32,
              left: -32,
              child: Container(
                width: 128,
                height: 128,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: _C.white.withAlpha(20),
                ),
              ),
            ),
            // 内容
            Padding(
              padding: const EdgeInsets.all(28),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 位置
                  Row(
                    children: [
                      const Icon(Icons.location_on, size: 16, color: _C.white),
                      const SizedBox(width: 4),
                      Text(
                        _locationLabel,
                        style: const TextStyle(fontSize: 14, color: _C.white),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  // 温度 + 天气图标
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '${w.temperature.round()}',
                                  style: const TextStyle(
                                    fontSize: 72,
                                    fontWeight: FontWeight.w900,
                                    color: _C.white,
                                    height: 0.9,
                                    letterSpacing: -2,
                                  ),
                                ),
                                const Text(
                                  '°',
                                  style: TextStyle(
                                    fontSize: 32,
                                    fontWeight: FontWeight.w700,
                                    color: _C.white,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text(
                              w.skyconText,
                              style: const TextStyle(fontSize: 18, color: _C.white),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '体感 ${(w.temperature + 2).round()}° · 空气${w.aqiText}',
                              style: const TextStyle(fontSize: 13, color: _C.white),
                            ),
                          ],
                        ),
                      ),
                      // 天气图标
                      _buildWeatherIcon(w, size: 100),
                    ],
                  ),
                  const SizedBox(height: 20),
                  // 最高/最低温 + 更新时间
                  Container(
                    padding: const EdgeInsets.only(top: 16),
                    decoration: const BoxDecoration(
                      border: Border(
                        top: BorderSide(color: _C.white, width: 0.15),
                      ),
                    ),
                    child: Row(
                      children: [
                        _heroStat(Icons.arrow_upward, '最高', '31°'),
                        const SizedBox(width: 24),
                        _heroStat(Icons.arrow_downward, '最低', '19°'),
                        const Spacer(),
                        Row(
                          children: [
                            const Icon(Icons.access_time, size: 14, color: _C.white),
                            const SizedBox(width: 4),
                            Text('更新 $_updateTime', style: const TextStyle(fontSize: 13, color: _C.white)),
                          ],
                        ),
                      ],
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

  Widget _heroStat(IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(icon, size: 16, color: _C.white),
        const SizedBox(width: 4),
        Text('$label ', style: const TextStyle(fontSize: 13, color: _C.white)),
        Text(value, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: _C.white)),
      ],
    );
  }

  // ========== ⑥ Warning Banner ==========
  Widget _buildWarningBanner(CaiyunRealtime w) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: _C.red,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: _C.white.withAlpha(38),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(Icons.warning_amber_rounded, color: _C.white, size: 20),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    w.warningLabel,
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: _C.white, height: 1.3),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    w.careTip,
                    style: const TextStyle(fontSize: 13, color: _C.white, height: 1.5),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ========== ② Real-time Data Grid ==========
  Widget _buildDataGrid(CaiyunRealtime w) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: GridView.count(
        crossAxisCount: 3,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        childAspectRatio: 1.0,
        children: [
          _dataCard(Icons.water_drop, '${w.humidity.round()}%', '湿度', _C.blue),
          _dataCard(Icons.air, '${w.windSpeed.toStringAsFixed(1)}级', '风速', _C.green),
          _dataCard(Icons.visibility, '${w.visibility.toStringAsFixed(1)}km', '能见度', _C.warm600),
          _dataCard(Icons.speed, '1012 hPa', '气压', _C.orange),
          _dataCard(Icons.spa, '${w.aqi}', w.aqiText, _C.green),
          _dataCard(Icons.wb_sunny, '5', '中等', _C.orange),
        ],
      ),
    );
  }

  Widget _dataCard(IconData icon, String value, String label, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _C.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _C.warm100),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: color.withAlpha(25),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, size: 20, color: color),
          ),
          const SizedBox(height: 12),
          Text(
            value,
            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w900, color: _C.ink900, height: 1),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: const TextStyle(fontSize: 13, color: _C.ink600, fontWeight: FontWeight.w500),
          ),
        ],
      ),
    );
  }

  // ========== ③ Hourly Forecast ==========
  Widget _buildHourlyForecast(CaiyunHourly hourly) {
    final items = hourly.hours.take(12).toList();

    return SizedBox(
      height: 130,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        itemCount: items.length,
        separatorBuilder: (_, __) => const SizedBox(width: 12),
        itemBuilder: (context, index) {
          final h = items[index];
          final isNow = index == 0;
          final isRain = h.hasRain;

          return Container(
            width: 76,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: isNow ? _C.orange : (isRain ? _C.blue.withAlpha(20) : _C.white),
              borderRadius: BorderRadius.circular(16),
              border: isNow ? null : Border.all(color: isRain ? _C.blue.withAlpha(50) : _C.warm100),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  index == 0 ? '现在' : '${h.dateTime.hour.toString().padLeft(2, '0')}:00',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: isNow ? FontWeight.w700 : FontWeight.w500,
                    color: isNow ? _C.white : (isRain ? _C.blue : _C.ink500),
                  ),
                ),
                const SizedBox(height: 8),
                Icon(
                  _hourlyIcon(h.skycon),
                  size: 28,
                  color: isNow ? _C.white : (isRain ? _C.blue : _C.ink700),
                ),
                const SizedBox(height: 8),
                Text(
                  '${h.temperature.round()}°',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w900,
                    color: isNow ? _C.white : (isRain ? _C.blue : _C.ink900),
                  ),
                ),
                if (isRain) ...[
                  const SizedBox(height: 2),
                  Text(
                    h.skyconText,
                    style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: _C.blue),
                  ),
                ],
              ],
            ),
          );
        },
      ),
    );
  }

  // ========== ④ 7-Day Forecast ==========
  Widget _buildDailyForecast(CaiyunDaily daily) {
    final days = daily.days.take(7).toList();

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Container(
        decoration: BoxDecoration(
          color: _C.white,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: _C.warm100),
        ),
        child: Column(
          children: List.generate(days.length, (index) {
            final d = days[index];
            final isFirst = index == 0;
            final isLast = index == days.length - 1;

            return Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              decoration: BoxDecoration(
                border: isLast ? null : const Border(
                  bottom: BorderSide(color: Color(0xFFF5EDE3)),
                ),
              ),
              child: Row(
                children: [
                  // 日期
                  SizedBox(
                    width: 56,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          isFirst ? '今天' : (index == 1 ? '明天' : d.weekDay),
                          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: _C.ink900),
                        ),
                        Text(
                          d.dateStr,
                          style: const TextStyle(fontSize: 12, color: _C.ink500),
                        ),
                      ],
                    ),
                  ),
                  // 天气图标 + 描述
                  SizedBox(
                    width: 80,
                    child: Row(
                      children: [
                        Icon(_dailyIcon(d.skycon), size: 28, color: d.hasRain ? _C.blue : _C.warm400),
                        const SizedBox(width: 6),
                        Text(
                          d.skyconText,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: d.hasRain ? FontWeight.w700 : FontWeight.w500,
                            color: d.hasRain ? _C.blue : _C.ink600,
                          ),
                        ),
                      ],
                    ),
                  ),
                  // 温度条
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      child: Container(
                        height: 4,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(2),
                          gradient: const LinearGradient(
                            colors: [_C.blueLight, _C.warm400, _C.orange],
                          ),
                        ),
                      ),
                    ),
                  ),
                  // 温度
                  SizedBox(
                    width: 64,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Text(
                          '${d.temperatureHigh.round()}°',
                          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: _C.ink900),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          '${d.temperatureLow.round()}°',
                          style: const TextStyle(fontSize: 14, color: _C.ink500),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          }),
        ),
      ),
    );
  }

  // ========== ⑤ Life Index ==========
  Widget _buildLifeIndex(CaiyunRealtime w) {
    final bool hasRain = w.hasPrecipitation;
    final bool isHot = w.temperature > 35;
    final bool isCold = w.temperature < 10;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        children: [
          _lifeCard(
            icon: Icons.checkroom,
            iconColor: _C.orange,
            title: '穿衣指数',
            tag: isCold ? '较冷' : (isHot ? '炎热' : '较舒适'),
            tagColor: isCold ? _C.blue : (isHot ? _C.red : _C.orange),
            desc: isCold
                ? '今天温度较低，建议穿厚外套、毛衣，注意保暖。老人体感更冷，记得多穿一件。'
                : isHot
                    ? '今日高温，穿轻薄透气的短袖即可。出门记得戴帽子遮阳，避免中暑。'
                    : '今天温度适宜，建议穿短袖、薄衬衫。傍晚可能变凉，出门带件薄外套，别着凉。',
          ),
          const SizedBox(height: 12),
          _lifeCard(
            icon: Icons.directions_run,
            iconColor: _C.green,
            title: '运动指数',
            tag: hasRain ? '不宜' : '适宜',
            tagColor: hasRain ? _C.red : _C.green,
            desc: hasRain
                ? '今天有雨，不建议外出锻炼。可以在家里走走、做做伸展操，等天气好了再出门散步。'
                : '天气不错，适合出门散步、打太极。建议清晨或傍晚出门，避开中午高温时段。',
          ),
          const SizedBox(height: 12),
          _lifeCard(
            icon: Icons.wb_sunny,
            iconColor: _C.warm600,
            title: '紫外线',
            tag: '中等',
            tagColor: _C.orange,
            desc: '上午阳光较强，出门记得戴帽子、打伞。下午云层增多，紫外线会减弱一些。',
          ),
          const SizedBox(height: 12),
          _lifeCard(
            icon: Icons.local_car_wash,
            iconColor: _C.blue,
            title: '洗车指数',
            tag: hasRain ? '不宜' : '适宜',
            tagColor: hasRain ? _C.red : _C.green,
            desc: hasRain
                ? '今天有雨，洗车容易被雨水弄脏。建议等晴天再洗，省得白忙一场。'
                : '今天天气不错，适合洗车。洗完记得打蜡，保护车漆。',
          ),
        ],
      ),
    );
  }

  Widget _lifeCard({
    required IconData icon,
    required Color iconColor,
    required String title,
    required String tag,
    required Color tagColor,
    required String desc,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: _C.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _C.warm100),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: iconColor.withAlpha(25),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(icon, size: 24, color: iconColor),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: _C.ink900)),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                      decoration: BoxDecoration(
                        color: tagColor.withAlpha(25),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        tag,
                        style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: tagColor),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  desc,
                  style: const TextStyle(fontSize: 14, color: _C.ink600, height: 1.5),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ========== 辅助 Widget ==========
  Widget _buildSectionTitle(String title, IconData icon) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        children: [
          Icon(icon, size: 20, color: _C.orange),
          const SizedBox(width: 8),
          Text(
            title,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: _C.ink900),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title, String subtitle) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              const Icon(Icons.access_time_rounded, size: 20, color: _C.orange),
              const SizedBox(width: 8),
              Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: _C.ink900)),
            ],
          ),
          Text(subtitle, style: const TextStyle(fontSize: 14, color: _C.ink500)),
        ],
      ),
    );
  }

  // ========== 天气图标 ==========
  Widget _buildWeatherIcon(CaiyunRealtime w, {double size = 48}) {
    final s = w.skycon;
    if (s.contains('CLEAR')) {
      return Icon(Icons.wb_sunny, size: size, color: const Color(0xFFFFD93D));
    }
    if (s.contains('PARTLY_CLOUDY')) {
      return Icon(Icons.cloud_queue, size: size, color: _C.warm200);
    }
    if (s.contains('CLOUDY')) {
      return Icon(Icons.cloud, size: size, color: _C.ink500);
    }
    if (s.contains('RAIN')) {
      return Icon(Icons.grain, size: size, color: _C.blue);
    }
    if (s.contains('SNOW')) {
      return Icon(Icons.ac_unit, size: size, color: _C.blueLight);
    }
    if (s.contains('FOG') || s.contains('HAZE')) {
      return Icon(Icons.foggy, size: size, color: _C.ink500);
    }
    return Icon(Icons.cloud, size: size, color: _C.ink500);
  }

  IconData _hourlyIcon(String skycon) {
    if (skycon.contains('CLEAR')) return Icons.wb_sunny;
    if (skycon.contains('PARTLY_CLOUDY')) return Icons.cloud_queue;
    if (skycon.contains('CLOUDY')) return Icons.cloud;
    if (skycon.contains('RAIN')) return Icons.grain;
    if (skycon.contains('SNOW')) return Icons.ac_unit;
    if (skycon.contains('FOG') || skycon.contains('HAZE')) return Icons.foggy;
    return Icons.cloud;
  }

  IconData _dailyIcon(String skycon) {
    if (skycon.contains('CLEAR')) return Icons.wb_sunny;
    if (skycon.contains('PARTLY_CLOUDY')) return Icons.cloud_queue;
    if (skycon.contains('CLOUDY')) return Icons.cloud;
    if (skycon.contains('RAIN')) return Icons.grain;
    if (skycon.contains('SNOW')) return Icons.ac_unit;
    if (skycon.contains('FOG') || skycon.contains('HAZE')) return Icons.foggy;
    return Icons.cloud;
  }

  static const String _locationLabel = '北京 · 朝阳区';
}
