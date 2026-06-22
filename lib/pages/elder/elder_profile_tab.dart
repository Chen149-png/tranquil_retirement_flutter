import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../providers/app_provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/emergency_provider.dart';
import '../../providers/location_provider.dart';
import '../shared/emergency_page.dart';
import '../shared/home_location_page.dart';
import '../shared/family_bind_page.dart';
import 'health_data_page.dart';

// ============ 颜色常量 ============
class _PColors {
  static const warmBg = Color(0xFFFFF9F0);
  static const warmCard = Color(0xFFFFF5E6);
  static const brick = Color(0xFFC45A1A);
  static const ink = Color(0xFF1A1A1A);
  static const inkSecondary = Color(0xFF333333);
  static const inkTertiary = Color(0xFF666666);
  static const alertRed = Color(0xFFB8321A);
  static const successGreen = Color(0xFF2D6A3E);
  static const warmBorder = Color(0xFFF0E0CC);
}

class ElderProfileTab extends StatefulWidget {
  // ignore: prefer_const_constructors_in_immutables
  ElderProfileTab({super.key});

  @override
  State<ElderProfileTab> createState() => _ElderProfileTabState();
}

class _ElderProfileTabState extends State<ElderProfileTab>
    with TickerProviderStateMixin {
  bool _showChildrenModal = false;
  late final AnimationController _modalAnimCtrl;
  late final Animation<double> _modalSlideAnim;
  late final Animation<double> _overlayFadeAnim;

  @override
  void initState() {
    super.initState();
    _modalAnimCtrl = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    _modalSlideAnim = CurvedAnimation(
      parent: _modalAnimCtrl,
      curve: Curves.easeOutCubic,
    );
    _overlayFadeAnim = CurvedAnimation(
      parent: _modalAnimCtrl,
      curve: Curves.easeOut,
    );
  }

  @override
  void dispose() {
    _modalAnimCtrl.dispose();
    super.dispose();
  }

  void _openChildrenModal() {
    setState(() => _showChildrenModal = true);
    _modalAnimCtrl.forward();
  }

  void _closeChildrenModal() {
    _modalAnimCtrl.reverse().then((_) {
      if (mounted) setState(() => _showChildrenModal = false);
    });
  }

  Future<void> _callPhone(String number) async {
    final uri = Uri.parse('tel:$number');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    }
  }

  @override
  Widget build(BuildContext context) {
    final appProvider = context.watch<AppProvider>();
    final emergencyProvider = context.watch<EmergencyProvider>();
    final locationProvider = context.watch<LocationProvider>();
    final primaryContact = emergencyProvider.primaryContact;
    final contacts = emergencyProvider.contacts;

    return SafeArea(
      top: false,
      bottom: false,
      child: Stack(
        children: [
          // 主内容
          Container(
            color: _PColors.warmBg,
            child: SingleChildScrollView(
              padding: const EdgeInsets.only(bottom: 100),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildProfileHeader(appProvider),
                  const SizedBox(height: 12),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildEmergencyCallBtn(contacts),
                        const SizedBox(height: 24),
                        _buildHealthCards(),
                        const SizedBox(height: 24),
                        _buildMedicationSection(),
                        const SizedBox(height: 24),
                        _buildSettingsSection(
                          context,
                          appProvider,
                          emergencyProvider,
                          locationProvider,
                        ),
                        const SizedBox(height: 24),
                        _buildAiAssistant(),
                        const SizedBox(height: 24),
                        _buildSwitchRoleBtn(appProvider),
                        const SizedBox(height: 12),
                        _buildLogoutBtn(context),
                        const SizedBox(height: 40),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          // 子女列表弹窗
          if (_showChildrenModal)
            _buildChildrenModal(
              contacts,
              primaryContact,
              appProvider,
            ),
        ],
      ),
    );
  }

  // ========== 顶部个人信息区 ==========
  Widget _buildProfileHeader(AppProvider appProvider) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 56, 20, 8),
      color: _PColors.warmBg,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // 头像
          Stack(
            clipBehavior: Clip.none,
            children: [
              Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: _PColors.brick, width: 3),
                  boxShadow: [
                    BoxShadow(
                      color: _PColors.brick.withAlpha(30),
                      blurRadius: 8,
                    ),
                  ],
                ),
                child: ClipOval(
                  child: Image.asset(
                    'assets/images/10.jpg',
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(
                      color: _PColors.warmCard,
                      child: const Icon(
                        Icons.person,
                        size: 40,
                        color: _PColors.brick,
                      ),
                    ),
                  ),
                ),
              ),
              Positioned(
                bottom: -4,
                right: -4,
                child: Container(
                  width: 28,
                  height: 28,
                  decoration: BoxDecoration(
                    color: _PColors.successGreen,
                    shape: BoxShape.circle,
                    border: Border.all(color: _PColors.warmBg, width: 2.5),
                  ),
                  child: const Icon(
                    Icons.check,
                    size: 14,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(width: 20),
          // 信息
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      appProvider.userName.isNotEmpty
                          ? appProvider.userName
                          : '王建国',
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w700,
                        color: _PColors.ink,
                        height: 1.3,
                      ),
                    ),
                    const SizedBox(width: 8),
                    GestureDetector(
                      onTap: () => _showEditNameDialog(context, appProvider),
                      child: Container(
                        width: 32,
                        height: 32,
                        decoration: BoxDecoration(
                          color: _PColors.warmCard,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: const Icon(
                          Icons.edit,
                          size: 16,
                          color: _PColors.brick,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                const Text(
                  '72岁 · 身体健康',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w400,
                    color: _PColors.inkSecondary,
                    height: 1.6,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 4),
                      decoration: BoxDecoration(
                        color: _PColors.brick.withAlpha(25),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 8,
                            height: 8,
                            decoration: const BoxDecoration(
                              color: _PColors.brick,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 4),
                          const Text(
                            '在线',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                              color: _PColors.brick,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    const Text(
                      '已绑定子女',
                      style: TextStyle(
                        fontSize: 14,
                        color: _PColors.inkTertiary,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ========== 紧急呼叫按钮 ==========
  Widget _buildEmergencyCallBtn(List<dynamic> contacts) {
    return GestureDetector(
      onTap: contacts.isNotEmpty ? _openChildrenModal : null,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 24),
        decoration: BoxDecoration(
          color: _PColors.alertRed,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: _PColors.alertRed.withAlpha(77),
              blurRadius: 24,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: Colors.white.withAlpha(51),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.phone, size: 28, color: Colors.white),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    '一键呼叫子女',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                      height: 1.4,
                    ),
                  ),
                  Text(
                    contacts.isNotEmpty ? '点击选择要呼叫的子女' : '请先添加紧急联系人',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                      color: Color(0xCCFFFFFF),
                      height: 1.5,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right, size: 24, color: Color(0x99FFFFFF)),
          ],
        ),
      ),
    );
  }

  // ========== 子女列表弹窗 ==========
  Widget _buildChildrenModal(
    List<dynamic> contacts,
    dynamic primaryContact,
    AppProvider appProvider,
  ) {
    return Stack(
      children: [
        // 遮罩
        FadeTransition(
          opacity: _overlayFadeAnim,
          child: GestureDetector(
            onTap: _closeChildrenModal,
            child: Container(
              color: Colors.black.withAlpha(128),
            ),
          ),
        ),
        // 底部弹窗
        Align(
          alignment: Alignment.bottomCenter,
          child: SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0, 1),
              end: Offset.zero,
            ).animate(_modalSlideAnim),
            child: Container(
              decoration: const BoxDecoration(
                color: _PColors.warmBg,
                borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
              ),
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // 标题
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        '选择要呼叫的子女',
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w700,
                          color: _PColors.ink,
                          height: 1.3,
                        ),
                      ),
                      GestureDetector(
                        onTap: _closeChildrenModal,
                        child: Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: _PColors.warmCard,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: const Icon(
                            Icons.close,
                            size: 20,
                            color: _PColors.inkTertiary,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),

                  // 列表
                  if (contacts.isNotEmpty) ...[
                    ...contacts.map((c) => _buildChildItem(c)),
                    const SizedBox(height: 24),
                  ] else
                    _buildEmptyChildren(),

                  // 取消按钮
                  SizedBox(
                    width: double.infinity,
                    child: TextButton(
                      onPressed: _closeChildrenModal,
                      style: TextButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        backgroundColor: _PColors.inkTertiary.withAlpha(38),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      child: const Text(
                        '取消',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                          color: _PColors.inkSecondary,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildChildItem(dynamic contact) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: GestureDetector(
        onTap: () {
          _closeChildrenModal();
          _callPhone(contact.phoneNumber);
        },
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withAlpha(15),
                blurRadius: 16,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            children: [
              // 头像
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: _PColors.warmBorder, width: 2),
                ),
                child: ClipOval(
                  child: Container(
                    color: _PColors.warmCard,
                    child: const Icon(
                      Icons.person,
                      size: 30,
                      color: _PColors.brick,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 16),
              // 信息
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      contact.name,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        color: _PColors.ink,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${contact.relationship} · ${contact.maskedPhone}',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                        color: _PColors.inkTertiary,
                      ),
                    ),
                  ],
                ),
              ),
              // 呼叫图标
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: _PColors.successGreen.withAlpha(38),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.phone,
                  size: 28,
                  color: _PColors.successGreen,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyChildren() {
    return Column(
      children: [
        const SizedBox(height: 16),
        Container(
          width: 80,
          height: 80,
          decoration: BoxDecoration(
            color: _PColors.warmCard,
            shape: BoxShape.circle,
          ),
          child: const Icon(
            Icons.people_outline,
            size: 40,
            color: _PColors.inkTertiary,
          ),
        ),
        const SizedBox(height: 16),
        const Text(
          '暂无绑定子女',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w700,
            color: _PColors.ink,
          ),
        ),
        const SizedBox(height: 8),
        const Text(
          '请让子女在子女端绑定您的设备',
          style: TextStyle(
            fontSize: 18,
            color: _PColors.inkTertiary,
          ),
        ),
        const SizedBox(height: 24),
      ],
    );
  }

  // ========== 我的健康 ==========
  Widget _buildHealthCards() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              '我的健康',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w600,
                color: _PColors.ink,
                height: 1.4,
              ),
            ),
            GestureDetector(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const HealthDataPage(),
                  ),
                );
              },
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: _PColors.brick.withAlpha(25),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '查看全部',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                        color: _PColors.brick,
                      ),
                    ),
                    SizedBox(width: 4),
                    Icon(Icons.chevron_right, size: 16, color: _PColors.brick),
                  ],
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: _buildHealthItem(
                icon: Icons.favorite,
                label: '血压',
                value: '128/82',
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildHealthItem(
                icon: Icons.bolt,
                label: '心率',
                value: '72 bpm',
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildHealthItem(
                icon: Icons.water_drop,
                label: '血糖',
                value: '5.8 mmol',
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildHealthItem({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return GestureDetector(
      onTap: () {},
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: _PColors.warmCard,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: _PColors.brick.withAlpha(20),
              blurRadius: 20,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Column(
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: _PColors.brick.withAlpha(25),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Icon(icon, size: 28, color: _PColors.brick),
            ),
            const SizedBox(height: 12),
            Text(
              label,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: _PColors.ink,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              value,
              style: const TextStyle(
                fontSize: 14,
                color: _PColors.inkTertiary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ========== 今日用药 ==========
  Widget _buildMedicationSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              '今日用药',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w600,
                color: _PColors.ink,
                height: 1.4,
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: BoxDecoration(
                color: _PColors.successGreen.withAlpha(25),
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Text(
                '已完成 2/3',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: _PColors.successGreen,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        _buildMedicationItem(
          name: '阿司匹林肠溶片',
          detail: '早 8:00 · 1片 · 饭后服用',
          status: _MedStatus.done,
        ),
        const SizedBox(height: 12),
        _buildMedicationItem(
          name: '硝苯地平缓释片',
          detail: '午 12:30 · 1片 · 随餐服用',
          status: _MedStatus.pending,
        ),
        const SizedBox(height: 12),
        _buildMedicationItem(
          name: '维生素D钙片',
          detail: '晚 20:00 · 2片 · 睡前服用',
          status: _MedStatus.upcoming,
        ),
      ],
    );
  }

  Widget _buildMedicationItem({
    required String name,
    required String detail,
    required _MedStatus status,
  }) {
    final isDone = status == _MedStatus.done;
    final isPending = status == _MedStatus.pending;

    return Opacity(
      opacity: isDone ? 0.6 : 1.0,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isPending ? Colors.white : _PColors.warmCard,
          borderRadius: BorderRadius.circular(16),
          border: isPending
              ? Border.all(color: _PColors.brick.withAlpha(51), width: 2)
              : null,
          boxShadow: [
            BoxShadow(
              color: _PColors.brick.withAlpha(20),
              blurRadius: 20,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: isDone
                    ? _PColors.successGreen.withAlpha(38)
                    : isPending
                        ? _PColors.brick.withAlpha(25)
                        : _PColors.inkTertiary.withAlpha(25),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                isDone
                    ? Icons.check
                    : isPending
                        ? Icons.access_time
                        : Icons.inventory_2_outlined,
                size: 24,
                color: isDone
                    ? _PColors.successGreen
                    : isPending
                        ? _PColors.brick
                        : _PColors.inkTertiary,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight:
                          isPending ? FontWeight.w700 : FontWeight.w400,
                      color: isDone
                          ? _PColors.inkSecondary
                          : _PColors.ink,
                      decoration:
                          isDone ? TextDecoration.lineThrough : null,
                      height: 1.6,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    detail,
                    style: TextStyle(
                      fontSize: 14,
                      color: isPending
                          ? _PColors.brick
                          : _PColors.inkTertiary,
                      fontWeight: isPending ? FontWeight.w500 : null,
                    ),
                  ),
                ],
              ),
            ),
            if (isPending)
              GestureDetector(
                onTap: () {},
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(
                    color: _PColors.brick,
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                        color: _PColors.brick.withAlpha(64),
                        blurRadius: 14,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: const Text(
                    '确认',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                ),
              )
            else
              Text(
                isDone ? '已服' : '未开始',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: isDone
                      ? _PColors.successGreen
                      : _PColors.inkTertiary,
                ),
              ),
          ],
        ),
      ),
    );
  }

  // ========== 功能设置 ==========
  Widget _buildSettingsSection(
    BuildContext context,
    AppProvider appProvider,
    EmergencyProvider emergencyProvider,
    LocationProvider locationProvider,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          '功能设置',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w600,
            color: _PColors.ink,
            height: 1.4,
          ),
        ),
        const SizedBox(height: 16),
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withAlpha(15),
                blurRadius: 16,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            children: [
              _buildSettingsItem(
                icon: Icons.access_time,
                iconBgColor: _PColors.brick.withAlpha(25),
                iconColor: _PColors.brick,
                title: '用药提醒',
                subtitle: '管理服药时间和剂量',
                onTap: () {},
              ),
              _settingsDivider(),
              _buildSettingsItem(
                icon: Icons.people,
                iconBgColor: _PColors.alertRed.withAlpha(25),
                iconColor: _PColors.alertRed,
                title: '紧急联系人',
                subtitle:
                    '已设置 ${emergencyProvider.contacts.length} 位联系人',
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (_) => const EmergencyPage()),
                  );
                },
              ),
              _settingsDivider(),
              _buildSettingsItem(
                icon: Icons.location_on,
                iconBgColor: _PColors.successGreen.withAlpha(25),
                iconColor: _PColors.successGreen,
                title: '位置守护',
                subtitle: locationProvider.guardEnabled
                    ? '已开启 · 安全区域内'
                    : '已关闭',
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (_) => const HomeLocationPage()),
                  );
                },
                trailing: Switch(
                  value: locationProvider.guardEnabled,
                  activeTrackColor: _PColors.successGreen,
                  onChanged: locationProvider.hasHomeLocation
                      ? (v) => locationProvider.toggleGuard(v)
                      : (v) {
                          if (v) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('请先设置家庭地址')),
                            );
                          }
                        },
                ),
              ),
              _settingsDivider(),
              _buildSettingsItem(
                icon: Icons.family_restroom,
                iconBgColor: _PColors.brick.withAlpha(25),
                iconColor: _PColors.brick,
                title: '家庭绑定',
                subtitle: '生成绑定码给子女',
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (_) => const FamilyBindPage()),
                  );
                },
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _settingsDivider() {
    return const Divider(
      height: 1,
      thickness: 1,
      color: _PColors.warmBorder,
    );
  }

  Widget _buildSettingsItem({
    required IconData icon,
    required Color iconBgColor,
    required Color iconColor,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
    Widget? trailing,
  }) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: iconBgColor,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, size: 24, color: iconColor),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: _PColors.ink,
                      height: 1.6,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      fontSize: 14,
                      color: _PColors.inkTertiary,
                    ),
                  ),
                ],
              ),
            ),
            if (trailing != null)
              trailing
            else
              const Icon(
                Icons.chevron_right,
                size: 20,
                color: _PColors.inkTertiary,
              ),
          ],
        ),
      ),
    );
  }

  // ========== AI助手 ==========
  Widget _buildAiAssistant() {
    return GestureDetector(
      onTap: () {},
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withAlpha(15),
              blurRadius: 16,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: _PColors.brick.withAlpha(25),
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Icon(
                Icons.chat_bubble_outline,
                size: 28,
                color: _PColors.brick,
              ),
            ),
            const SizedBox(width: 16),
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'AI健康助手',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: _PColors.ink,
                    ),
                  ),
                  SizedBox(height: 2),
                  Text(
                    '随时咨询健康问题',
                    style: TextStyle(
                      fontSize: 14,
                      color: _PColors.inkTertiary,
                    ),
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: _PColors.brick,
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Text(
                '点击咨询',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: Colors.white,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ========== 切换子女端 ==========
  Widget _buildSwitchRoleBtn(AppProvider appProvider) {
    return Column(
      children: [
        SizedBox(
          width: double.infinity,
          child: TextButton.icon(
            onPressed: () {
              appProvider.switchRole(
                  appProvider.isElder ? 'child' : 'elder');
            },
            icon: Icon(
              Icons.swap_horiz,
              size: 24,
              color: appProvider.isElder ? _PColors.brick : _PColors.brick,
            ),
            label: Text(
              appProvider.isElder ? '切换到子女端' : '切换到长辈端',
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
              ),
            ),
            style: TextButton.styleFrom(
              foregroundColor: Colors.white,
              backgroundColor: _PColors.inkSecondary,
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        const Text(
          '切换后可查看和管理长辈健康数据',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 14,
            color: _PColors.inkTertiary,
          ),
        ),
      ],
    );
  }

  // ========== 退出登录 ==========
  Widget _buildLogoutBtn(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: TextButton.icon(
        onPressed: () => _showLogoutDialog(context),
        icon: const Icon(Icons.logout, size: 24, color: Colors.red),
        label: const Text(
          '退出登录',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: Colors.red,
          ),
        ),
        style: TextButton.styleFrom(
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: const BorderSide(color: Colors.red),
          ),
        ),
      ),
    );
  }

  // ========== 弹窗 ==========
  void _showLogoutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('退出登录'),
        content: const Text('确定要退出登录吗？退出后需要重新验证手机号。'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('取消'),
          ),
          FilledButton(
            onPressed: () {
              context.read<AuthProvider>().signOut();
              Navigator.pop(ctx);
            },
            style: FilledButton.styleFrom(
              backgroundColor: Colors.red,
            ),
            child: const Text('退出'),
          ),
        ],
      ),
    );
  }

  void _showEditNameDialog(BuildContext context, AppProvider provider) {
    final controller = TextEditingController(text: provider.userName);
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('修改昵称'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(
            hintText: '请输入昵称',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('取消'),
          ),
          FilledButton(
            onPressed: () {
              provider.setUserName(controller.text.trim());
              Navigator.pop(ctx);
            },
            child: const Text('确定'),
          ),
        ],
      ),
    );
  }
}

enum _MedStatus { done, pending, upcoming }
