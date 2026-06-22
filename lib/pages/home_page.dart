import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_provider.dart';
import 'elder/elder_home_tab.dart';
import 'elder/elder_health_tab.dart';
import 'elder/elder_message_tab.dart';
import 'elder/elder_profile_tab.dart';
import 'child/child_dashboard_tab.dart';
import 'shared/health_info_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _currentIndex = 0;
  String _lastRole = 'elder';
  late final PageController _pageController;

  // 预构建的 tab 列表，不在 build 中动态创建
  late final List<Widget> _elderTabs;
  late final List<Widget> _childTabs;

  @override
  void initState() {
    super.initState();
    _pageController = PageController(initialPage: _currentIndex);
    _elderTabs = <Widget>[
      const ElderHomeTab(),
      const HealthInfoPage(key: ValueKey('elder_health_info')),
      const ElderHealthTab(),
      const ElderMessageTab(),
      ElderProfileTab(key: const Key('elder_profile')),
    ];
    _childTabs = <Widget>[
      const ChildDashboardTab(),
      const HealthInfoPage(key: ValueKey('child_health_info')),
      ElderProfileTab(key: const Key('child_profile')),
    ];
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final isElder = context.read<AppProvider>().isElder;
    final role = isElder ? 'elder' : 'child';
    if (_lastRole != role) {
      _lastRole = role;
      if (_currentIndex >= (isElder ? 4 : 3)) {
        _currentIndex = 0;
        _pageController.jumpToPage(0);
      }
    }
  }

  void _switchTab(int index) {
    setState(() => _currentIndex = index);
    _pageController.animateToPage(index,
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeInOut);
  }

  @override
  Widget build(BuildContext context) {
    final appProvider = context.watch<AppProvider>();
    final isElder = appProvider.isElder;

    final maxIndex = isElder ? 4 : 2;
    final safeIndex = _currentIndex.clamp(0, maxIndex);

    final tabs = isElder ? _elderTabs : _childTabs;

    // 用 Key 确保 PageView 在角色切换时重建
    final pageKey = ValueKey('pages_${isElder ? "e" : "c"}');

    return Scaffold(
      body: PageView(
        key: pageKey,
        controller: _pageController,
        physics: const NeverScrollableScrollPhysics(),
        children: tabs,
      ),
      bottomNavigationBar: isElder
          ? _buildElderBottomNav(safeIndex)
          : NavigationBar(
              selectedIndex: safeIndex,
              onDestinationSelected: _switchTab,
              destinations: const [
                NavigationDestination(icon: Icon(Icons.dashboard_outlined), selectedIcon: Icon(Icons.dashboard), label: '看板'),
                NavigationDestination(icon: Icon(Icons.article_outlined), selectedIcon: Icon(Icons.article), label: '资讯'),
                NavigationDestination(icon: Icon(Icons.settings_outlined), selectedIcon: Icon(Icons.settings), label: '设置'),
              ],
            ),
    );
  }

  // ========== 长辈端底部导航 ==========
  static const _navInactive = Color(0xFF999999);
  static const _navActive = Color(0xFFC45A1A);

  Widget _buildElderBottomNav(int safeIndex) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: Color(0xFFEEEEEE))),
        boxShadow: [
          BoxShadow(
            color: Color(0x0D000000),
            blurRadius: 20,
            offset: Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(8, 8, 8, 12),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              _navItem(
                icon: Icons.home,
                label: '首页',
                index: 0,
                selectedIndex: safeIndex,
              ),
              _navItem(
                icon: Icons.article_outlined,
                label: '资讯',
                index: 1,
                selectedIndex: safeIndex,
              ),
              // 中间突出健康按钮
              _navCenterBtn(
                index: 2,
                selectedIndex: safeIndex,
              ),
              _navItem(
                icon: Icons.chat_bubble_outline,
                label: '消息',
                index: 3,
                selectedIndex: safeIndex,
              ),
              _navItem(
                icon: Icons.person_outline,
                label: '我的',
                index: 4,
                selectedIndex: safeIndex,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _navItem({
    required IconData icon,
    required String label,
    required int index,
    required int selectedIndex,
  }) {
    final isSelected = selectedIndex == index;
    return GestureDetector(
      onTap: () => _switchTab(index),
      behavior: HitTestBehavior.opaque,
      child: SizedBox(
        width: 64,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 28,
              color: isSelected ? _navActive : _navInactive,
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: TextStyle(
                fontSize: 13,
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w400,
                color: isSelected ? _navActive : _navInactive,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _navCenterBtn({
    required int index,
    required int selectedIndex,
  }) {
    final isSelected = selectedIndex == index;
    return GestureDetector(
      onTap: () => _switchTab(index),
      child: Transform.translate(
        offset: const Offset(0, -12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: _navActive,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: _navActive.withAlpha(102),
                    blurRadius: 20,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: const Icon(
                Icons.show_chart,
                size: 28,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              '健康',
              style: TextStyle(
                fontSize: 13,
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w400,
                color: isSelected ? _navActive : _navInactive,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
