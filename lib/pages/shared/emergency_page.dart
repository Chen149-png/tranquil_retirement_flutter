import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:geolocator/geolocator.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../providers/emergency_provider.dart';
import '../../models/emergency_contact.dart';
import '../../services/native_sos_service.dart';

// ============ 颜色常量 ============
class _EColors {
  static const warmBg = Color(0xFFFFF9F0);
  static const warmCream = Color(0xFFFFF3E0);
  static const brickRed = Color(0xFFC45A1A);
  static const sosRed = Color(0xFF8B0000);
  static const inkBlack = Color(0xFF000000);
  static const inkGray = Color(0xFF333333);
  static const inkLight = Color(0xFF555555);
  static const warnYellow = Color(0xFFB8860B);
  static const cardBg = Color(0xFFFFFFFF);
}

// ============ 主页面 ============
class EmergencyPage extends StatefulWidget {
  const EmergencyPage({super.key});

  @override
  State<EmergencyPage> createState() => _EmergencyPageState();
}

class _EmergencyPageState extends State<EmergencyPage>
    with TickerProviderStateMixin {
  // ---------- SOS 脉冲动画 ----------
  late AnimationController _pulseController;
  late Animation<double> _pulseAnim;

  // ---------- 删除确认 ----------
  int? _deletingIndex;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000),
    )..repeat(reverse: true);
    _pulseAnim = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  // ---------- 点击 SOS 直接触发 ----------
  Future<void> _triggerSOS() async {
    final emergencyProvider = context.read<EmergencyProvider>();
    final contact = emergencyProvider.primaryContact;

    if (contact == null) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('请先添加紧急联系人'),
            backgroundColor: _EColors.sosRed,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
      return;
    }

    // 直接显示 SOS 全屏呼叫界面，覆盖层内部自动执行发短信+打电话
    if (!mounted) return;
    Navigator.of(context).push(
      PageRouteBuilder(
        opaque: false,
        barrierDismissible: false,
        barrierColor: Colors.transparent,
        pageBuilder: (_, __, ___) => _SOSCallingOverlay(contact: contact),
      ),
    );
  }

  void _showToast(String text) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(text),
        backgroundColor: _EColors.inkBlack,
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  // ---------- 拨打电话 ----------
  Future<void> _makeCall(String phoneNumber) async {
    final telUri = Uri(scheme: 'tel', path: phoneNumber);
    if (await canLaunchUrl(telUri)) {
      await launchUrl(telUri, mode: LaunchMode.externalApplication);
    }
  }

  // ---------- 构建 ----------
  @override
  Widget build(BuildContext context) {
    final provider = context.watch<EmergencyProvider>();
    final contacts = provider.contacts;

    // 排序：主联系人优先
    final sorted = List<EmergencyContact>.from(contacts)
      ..sort((a, b) => (b.isPrimary ? 1 : 0).compareTo(a.isPrimary ? 1 : 0));

    return Scaffold(
      backgroundColor: _EColors.warmBg,
      body: SafeArea(
        child: Stack(
          children: [
            SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                children: [
                  const SizedBox(height: 12),
                  _buildHeader(),
                  const SizedBox(height: 24),
                  _buildSOSButton(),
                  const SizedBox(height: 28),
                  _buildContactSection(sorted, provider),
                  const SizedBox(height: 20),
                  _buildAddButton(),
                  const SizedBox(height: 16),
                  _buildTipCard(),
                  const SizedBox(height: 120),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ---------- 顶部导航 ----------
  Widget _buildHeader() {
    return Row(
      children: [
        _iconBtn(Icons.arrow_back, onTap: () => Navigator.pop(context)),
        const Spacer(),
        const Text(
          '紧急联系人',
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.bold,
            color: _EColors.inkBlack,
          ),
        ),
        const Spacer(),
        _iconBtn(
          Icons.help_outline,
          color: _EColors.inkGray,
          onTap: () => _showToast('紧急情况下点击SOS按钮即可呼叫'),
        ),
      ],
    );
  }

  Widget _iconBtn(IconData icon, {Color? color, VoidCallback? onTap}) {
    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(24),
      child: InkWell(
        borderRadius: BorderRadius.circular(24),
        onTap: onTap,
        child: Container(
          width: 48,
          height: 48,
          alignment: Alignment.center,
          child: Icon(icon, color: color ?? _EColors.inkBlack, size: 28),
        ),
      ),
    );
  }

  // ---------- SOS 按钮区域 ----------
  Widget _buildSOSButton() {
    final pulseSize = _pulseAnim.value * 20;
    return Column(
      children: [
        Stack(
          alignment: Alignment.center,
          children: [
            // 外层光晕
            Positioned.fill(
              child: IgnorePointer(
                child: AnimatedBuilder(
                  animation: _pulseController,
                  builder: (_, __) => Container(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: _EColors.sosRed.withAlpha(
                            (64 * (1 - _pulseAnim.value)).toInt(),
                          ),
                          blurRadius: 20 + pulseSize,
                          spreadRadius: pulseSize,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            // 外环
            Container(
              width: 166,
              height: 166,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: _EColors.sosRed.withAlpha(51),
                  width: 2,
                ),
              ),
            ),
            // SOS 按钮
            GestureDetector(
              onTap: _triggerSOS,
              child: Container(
                width: 140,
                height: 140,
                decoration: BoxDecoration(
                  color: _EColors.sosRed,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: _EColors.sosRed.withAlpha(89),
                      blurRadius: 32,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.phone,
                        color: Colors.white, size: 40),
                    const SizedBox(height: 4),
                    const Text(
                      '一键呼救',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),
        // 提示文字
        const Text(
          '点击按钮 立即呼叫紧急联系人',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 15, color: _EColors.inkGray),
        ),
      ],
    );
  }

  // ---------- 联系人区域 ----------
  Widget _buildContactSection(
    List<EmergencyContact> contacts,
    EmergencyProvider provider,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Icon(Icons.verified, color: _EColors.sosRed, size: 24),
            const SizedBox(width: 8),
            const Text(
              '紧急联系人',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: _EColors.inkBlack,
              ),
            ),
            const SizedBox(width: 8),
            Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
              decoration: BoxDecoration(
                color: _EColors.brickRed.withAlpha(25),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                '${contacts.length}人',
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: _EColors.brickRed,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        if (contacts.isEmpty)
          _buildEmptyState()
        else
          ...contacts.asMap().entries.map(
                (e) => _buildContactCard(e.value, e.key, provider),
              ),
      ],
    );
  }

  Widget _buildEmptyState() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 40),
      decoration: BoxDecoration(
        color: _EColors.cardBg,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              color: _EColors.warmCream,
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.people_outline,
                size: 40, color: Color(0x66_555555)),
          ),
          const SizedBox(height: 16),
          const Text(
            '暂无紧急联系人',
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w500,
              color: _EColors.inkGray,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            '请添加至少一位紧急联系人',
            style: TextStyle(fontSize: 14, color: _EColors.inkLight),
          ),
        ],
      ),
    );
  }

  Widget _buildContactCard(
    EmergencyContact contact,
    int index,
    EmergencyProvider provider,
  ) {
    final isPrimary = contact.isPrimary;
    final initial = contact.name.isNotEmpty ? contact.name[0] : '?';

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Container(
        decoration: BoxDecoration(
          color: _EColors.cardBg,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isPrimary
                ? _EColors.brickRed.withAlpha(77)
                : Colors.transparent,
            width: isPrimary ? 2 : 1,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withAlpha(15),
              blurRadius: 12,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          children: [
            // 主体行
            Padding(
              padding: const EdgeInsets.all(20),
              child: Row(
                children: [
                  // 头像
                  Container(
                    width: 56,
                    height: 56,
                    decoration: BoxDecoration(
                      color: isPrimary
                          ? _EColors.brickRed
                          : _EColors.inkLight.withAlpha(51),
                      shape: BoxShape.circle,
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      initial,
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: isPrimary ? Colors.white : _EColors.inkBlack,
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  // 信息
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(
                              contact.name,
                              style: const TextStyle(
                                fontSize: 19,
                                fontWeight: FontWeight.bold,
                                color: _EColors.inkBlack,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 2),
                              decoration: BoxDecoration(
                                color: Colors.grey.shade100,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Text(
                                contact.relationship,
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w500,
                                  color: _EColors.inkGray,
                                ),
                              ),
                            ),
                            if (isPrimary) ...[
                              const SizedBox(width: 6),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 8, vertical: 2),
                                decoration: BoxDecoration(
                                  color: _EColors.warnYellow.withAlpha(25),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: const Text(
                                  '主要',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w500,
                                    color: _EColors.warnYellow,
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          contact.maskedPhone,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
                            color: _EColors.inkGray,
                          ),
                        ),
                      ],
                    ),
                  ),
                  // 呼叫按钮
                  GestureDetector(
                    onTap: () => _makeCall(contact.phoneNumber),
                    child: Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: _EColors.brickRed,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: _EColors.brickRed.withAlpha(77),
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: const Icon(Icons.phone,
                          color: Colors.white, size: 24),
                    ),
                  ),
                ],
              ),
            ),
            // 展开操作栏（仅主联系人）
            if (isPrimary)
              Container(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
                child: Row(
                  children: [
                    Expanded(
                      child: _actionBtn(
                        icon: Icons.edit,
                        label: '编辑',
                        onTap: () => _showAddSheet(editContact: contact),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _actionBtn(
                        icon: Icons.star,
                        label: '已设为默认',
                        textColor: _EColors.brickRed,
                        onTap: () {
                          provider.setPrimary(index);
                          _showToast('已设为默认联系人');
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    _actionBtn(
                      icon: Icons.delete,
                      width: 44,
                      bgColor: Colors.red.shade50,
                      iconColor: Colors.red.shade600,
                      onTap: () => _confirmDelete(index),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _actionBtn({
    required IconData icon,
    String label = '',
    required VoidCallback onTap,
    Color? textColor,
    Color? bgColor,
    Color? iconColor,
    double? width,
  }) {
    final showLabel = label.isNotEmpty;
    return Material(
      color: bgColor ?? _EColors.warmCream,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: SizedBox(
          width: width,
          height: 44,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 20, color: iconColor ?? textColor),
              if (showLabel) ...[
                const SizedBox(width: 6),
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w500,
                    color: textColor ?? _EColors.inkBlack,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  // ---------- 删除确认 ----------
  void _confirmDelete(int index) {
    _deletingIndex = index;
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        contentPadding: const EdgeInsets.fromLTRB(24, 32, 24, 16),
        actionsPadding: const EdgeInsets.fromLTRB(24, 0, 24, 20),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                color: Colors.red.shade50,
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.warning_amber,
                  color: Colors.red, size: 32),
            ),
            const SizedBox(height: 16),
            const Text(
              '确认删除',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: _EColors.inkBlack,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              '删除后将无法恢复，是否继续？',
              style: TextStyle(fontSize: 15, color: _EColors.inkGray),
              textAlign: TextAlign.center,
            ),
          ],
        ),
        actions: [
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () {
                    _deletingIndex = null;
                    Navigator.pop(ctx);
                  },
                  style: OutlinedButton.styleFrom(
                    backgroundColor: Colors.grey.shade200,
                    foregroundColor: _EColors.inkBlack,
                    side: BorderSide.none,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  child: const Text('取消',
                      style: TextStyle(
                          fontSize: 16, fontWeight: FontWeight.bold)),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton(
                  onPressed: () {
                    if (_deletingIndex != null) {
                      context
                          .read<EmergencyProvider>()
                          .deleteContact(_deletingIndex!);
                      _showToast('联系人已删除');
                    }
                    _deletingIndex = null;
                    Navigator.pop(ctx);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  child: const Text('删除',
                      style: TextStyle(
                          fontSize: 16, fontWeight: FontWeight.bold)),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ---------- 添加按钮 ----------
  Widget _buildAddButton() {
    return SizedBox(
      width: double.infinity,
      height: 56,
      child: ElevatedButton.icon(
        onPressed: () => _showAddSheet(),
        style: ElevatedButton.styleFrom(
          backgroundColor: _EColors.brickRed,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          elevation: 4,
          shadowColor: _EColors.brickRed.withAlpha(77),
        ),
        icon: const Icon(Icons.add, size: 24),
        label: const Text(
          '添加紧急联系人',
          style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }

  // ---------- 提示卡片 ----------
  Widget _buildTipCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _EColors.warmCream,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.info_outline,
              color: _EColors.warnYellow, size: 20),
          const SizedBox(width: 12),
          const Expanded(
            child: Text(
              '温馨提示：请确保紧急联系人电话畅通，建议定期核对号码是否有效。紧急情况下，系统会依次拨打所有联系人。',
              style: TextStyle(
                fontSize: 14,
                color: _EColors.inkGray,
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ---------- 底部添加/编辑面板 ----------
  void _showAddSheet({EmergencyContact? editContact}) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _AddContactSheet(
        editContact: editContact,
        onSaved: (contact) {
          context.read<EmergencyProvider>().addContact(contact);
          _showToast(editContact != null ? '联系人已更新' : '联系人已添加');
        },
      ),
    );
  }
}

// ============ SOS 全屏呼叫覆盖层（自动执行发短信+打电话） ============
class _SOSCallingOverlay extends StatefulWidget {
  final EmergencyContact contact;

  const _SOSCallingOverlay({required this.contact});

  @override
  State<_SOSCallingOverlay> createState() => _SOSCallingOverlayState();
}

class _SOSCallingOverlayState extends State<_SOSCallingOverlay>
    with SingleTickerProviderStateMixin {
  late AnimationController _animCtrl;
  bool _executing = true;
  String _statusText = '正在获取位置...';

  @override
  void initState() {
    super.initState();
    _animCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    )..repeat(reverse: true);
    // 打开后立刻执行呼叫流程
    WidgetsBinding.instance.addPostFrameCallback((_) => _executeSOS());
  }

  @override
  void dispose() {
    _animCtrl.dispose();
    super.dispose();
  }

  Future<void> _executeSOS() async {
    final phone = widget.contact.phoneNumber;

    // 1. 获取位置
    String locationText;
    try {
      setState(() => _statusText = '正在获取位置...');
      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 8),
        ),
      );
      locationText =
          '紧急求助！我在 [${position.latitude.toStringAsFixed(4)}, ${position.longitude.toStringAsFixed(4)}]，请尽快联系我！';
    } catch (_) {
      locationText = '紧急求助！请尽快联系我！';
    }

    // 2. 发送短信（Android 后台直发 / iOS 弹出短信编辑器）
    setState(() => _statusText = '正在发送短信...');
    final smsSent = await NativeSOSService.sendSMS(phone, locationText);
    setState(() => _statusText = smsSent ? '短信已发送' : '短信发送失败，继续呼叫');

    // 3. 拨打电话（Android 直拨 / iOS telprompt 直拨）
    await Future.delayed(const Duration(milliseconds: 500));
    setState(() => _statusText = '正在拨打电话...');
    final callMade = await NativeSOSService.makeCall(phone);
    setState(() => _statusText = callMade ? '电话已拨出' : '拨号失败');

    // 4. 完成
    setState(() => _executing = false);
    await Future.delayed(const Duration(seconds: 2));
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      color: _EColors.sosRed,
      child: SafeArea(
        child: Stack(
          children: [
            Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  AnimatedBuilder(
                    animation: _animCtrl,
                    builder: (_, __) => Container(
                      width: 96,
                      height: 96,
                      decoration: BoxDecoration(
                        color: Colors.white.withAlpha(
                          (51 + (51 * _animCtrl.value)).toInt(),
                        ),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        _executing ? Icons.phone : Icons.check,
                        color: Colors.white,
                        size: 48,
                      ),
                    ),
                  ),
                  const SizedBox(height: 32),
                  Text(
                    _executing ? '正在呼叫' : '已完成',
                    style: const TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    widget.contact.name,
                    style: const TextStyle(fontSize: 20, color: Colors.white),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    widget.contact.maskedPhone,
                    style: const TextStyle(
                        fontSize: 16, color: Colors.white70),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    _statusText,
                    style: const TextStyle(fontSize: 14, color: Colors.white60),
                  ),
                  const SizedBox(height: 48),
                  // 取消按钮（仅在执行中显示）
                  if (_executing)
                    GestureDetector(
                      onTap: () => Navigator.of(context).pop(),
                      child: Container(
                        width: 80,
                        height: 80,
                        decoration: BoxDecoration(
                          color: Colors.white.withAlpha(51),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.close,
                            color: Colors.white, size: 40),
                      ),
                    )
                  else
                    GestureDetector(
                      onTap: () => Navigator.of(context).pop(),
                      child: Container(
                        width: 80,
                        height: 80,
                        decoration: BoxDecoration(
                          color: Colors.white.withAlpha(77),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.check,
                            color: Colors.white, size: 40),
                      ),
                    ),
                  const SizedBox(height: 16),
                  Text(
                    _executing ? '取消' : '返回',
                    style: const TextStyle(fontSize: 14, color: Colors.white60),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ============ 添加/编辑联系人底部面板 ============
class _AddContactSheet extends StatefulWidget {
  final EmergencyContact? editContact;
  final ValueChanged<EmergencyContact> onSaved;

  const _AddContactSheet({this.editContact, required this.onSaved});

  @override
  State<_AddContactSheet> createState() => _AddContactSheetState();
}

class _AddContactSheetState extends State<_AddContactSheet> {
  final _nameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  String _relation = '儿子';
  bool _isPrimary = false;

  bool get _isEditing => widget.editContact != null;

  @override
  void initState() {
    super.initState();
    if (widget.editContact != null) {
      _nameCtrl.text = widget.editContact!.name;
      _phoneCtrl.text = widget.editContact!.phoneNumber;
      _relation = widget.editContact!.relationship;
      _isPrimary = widget.editContact!.isPrimary;
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    super.dispose();
  }

  void _save() {
    final name = _nameCtrl.text.trim();
    final phone = _phoneCtrl.text.trim();

    if (name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('请输入姓名')),
      );
      return;
    }
    if (phone.isEmpty || phone.length < 11) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('请输入正确的手机号码')),
      );
      return;
    }

    widget.onSaved(EmergencyContact(
      id: widget.editContact?.id,
      name: name,
      phoneNumber: phone,
      relationship: _relation,
      isPrimary: _isPrimary,
    ));
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.9,
      ),
      decoration: const BoxDecoration(
        color: _EColors.warmBg,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // 拖拽条
          const SizedBox(height: 12),
          Container(
            width: 48,
            height: 5,
            decoration: BoxDecoration(
              color: Colors.grey.shade300,
              borderRadius: BorderRadius.circular(3),
            ),
          ),
          const SizedBox(height: 24),
          Text(
            _isEditing ? '编辑紧急联系人' : '添加紧急联系人',
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: _EColors.inkBlack,
            ),
          ),
          const SizedBox(height: 24),
          // 表单
          Flexible(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 40),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _label('姓名'),
                  const SizedBox(height: 8),
                  _textField(_nameCtrl, hint: '请输入联系人姓名'),
                  const SizedBox(height: 20),
                  _label('关系'),
                  const SizedBox(height: 8),
                  _buildRelationGrid(),
                  const SizedBox(height: 20),
                  _label('电话号码'),
                  const SizedBox(height: 8),
                  _textField(
                    _phoneCtrl,
                    hint: '请输入手机号码',
                    keyboardType: TextInputType.phone,
                    maxLength: 11,
                  ),
                  const SizedBox(height: 24),
                  _buildPrimaryToggle(),
                  const SizedBox(height: 32),
                  _buildButtons(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _label(String text) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 15,
        fontWeight: FontWeight.bold,
        color: _EColors.inkBlack,
      ),
    );
  }

  Widget _textField(
    TextEditingController ctrl, {
    String hint = '',
    TextInputType? keyboardType,
    int? maxLength,
  }) {
    return TextField(
      controller: ctrl,
      keyboardType: keyboardType,
      maxLength: maxLength,
      style: const TextStyle(fontSize: 17, color: _EColors.inkBlack),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(color: Colors.grey.shade400),
        counterText: '',
        filled: true,
        fillColor: _EColors.cardBg,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: Colors.grey.shade200, width: 2),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: Colors.grey.shade200, width: 2),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: _EColors.brickRed, width: 2),
        ),
      ),
    );
  }

  Widget _buildRelationGrid() {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: defaultRelationships.map((rel) {
        final selected = _relation == rel;
        return GestureDetector(
          onTap: () => setState(() => _relation = rel),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: BoxDecoration(
              color: selected ? _EColors.brickRed : _EColors.cardBg,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: selected ? _EColors.brickRed : Colors.grey.shade200,
                width: 2,
              ),
            ),
            child: Text(
              rel,
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w500,
                color: selected ? Colors.white : _EColors.inkGray,
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildPrimaryToggle() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '设为默认联系人',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  color: _EColors.inkBlack,
                ),
              ),
              SizedBox(height: 2),
              Text(
                '紧急情况下优先呼叫',
                style: TextStyle(fontSize: 13, color: _EColors.inkGray),
              ),
            ],
          ),
          Switch(
            value: _isPrimary,
            activeTrackColor: _EColors.brickRed,
            onChanged: (v) => setState(() => _isPrimary = v),
          ),
        ],
      ),
    );
  }

  Widget _buildButtons() {
    return Row(
      children: [
        Expanded(
          child: OutlinedButton(
            onPressed: () => Navigator.pop(context),
            style: OutlinedButton.styleFrom(
              backgroundColor: Colors.grey.shade200,
              foregroundColor: _EColors.inkBlack,
              side: BorderSide.none,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
              padding: const EdgeInsets.symmetric(vertical: 16),
            ),
            child: const Text('取消',
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: ElevatedButton(
            onPressed: _save,
            style: ElevatedButton.styleFrom(
              backgroundColor: _EColors.brickRed,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
              padding: const EdgeInsets.symmetric(vertical: 16),
              elevation: 4,
              shadowColor: _EColors.brickRed.withAlpha(77),
            ),
            child: const Text('保存',
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
          ),
        ),
      ],
    );
  }
}

