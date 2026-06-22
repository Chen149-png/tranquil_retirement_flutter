import 'package:flutter/material.dart';

// ============ 颜色常量 ============
class _C {
  static const cream = Color(0xFFFFF9F0);
  static const creamTop = Color(0xFFFFF5E6);
  static const ink = Color(0xFF000000);
  static const brick = Color(0xFFC45A1A);
  static const graphite = Color(0xFF333333);
  static const grey99 = Color(0xFF999999);
  static const white = Color(0xFFFFFFFF);
  static const border = Color(0xFFEEEEEE);
  static const unreadDot = Color(0xFFDC2626);
}

// 模拟消息数据
class _Message {
  final String avatar;
  final String name;
  final String preview;
  final String time;
  final bool unread;
  final String? badge;

  const _Message({
    required this.avatar,
    required this.name,
    required this.preview,
    required this.time,
    this.unread = false,
    this.badge,
  });
}

class ElderMessageTab extends StatelessWidget {
  const ElderMessageTab({super.key});

  static const _messages = [
    _Message(
      avatar: '👨‍👦',
      name: '儿子 王伟',
      preview: '爸，今天降温了，记得多穿件衣服。药吃了吗？',
      time: '08:30',
      unread: true,
      badge: '2',
    ),
    _Message(
      avatar: '👩‍👧',
      name: '女儿 王芳',
      preview: '周末我带孩子回来吃饭，您想吃什么我买',
      time: '昨天',
      unread: true,
      badge: '1',
    ),
    _Message(
      avatar: '💊',
      name: '用药提醒',
      preview: '今日用药提醒：硝苯地平缓释片 12:30',
      time: '昨天',
    ),
    _Message(
      avatar: '🏥',
      name: '社区通知',
      preview: '本周五社区体检，请携带身份证到活动中心',
      time: '6月14日',
    ),
    _Message(
      avatar: '📋',
      name: '健康报告',
      preview: '您本周的健康周报已生成，点击查看详情',
      time: '6月13日',
    ),
    _Message(
      avatar: '👨‍👦',
      name: '儿子 王伟',
      preview: '好的，我帮您预约了周五的体检',
      time: '6月12日',
    ),
    _Message(
      avatar: '🏠',
      name: '位置守护',
      preview: '今日位置守护正常，未发现异常出行',
      time: '6月12日',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _C.cream,
      body: SafeArea(
        child: Column(
          children: [
            // 顶部标题
            Container(
              height: 48,
              color: _C.creamTop,
              child: Center(
                child: Text(
                  '颐养知行',
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w900,
                    color: _C.brick,
                    letterSpacing: 2,
                  ),
                ),
              ),
            ),
            // 页面标题
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
              child: Row(
                children: [
                  const Text(
                    '消息中心',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w900,
                      color: _C.ink,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
                    decoration: BoxDecoration(
                      color: _C.brick.withAlpha(25),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Text(
                      '3条未读',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: _C.brick,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            // 消息列表
            Expanded(
              child: ListView.separated(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                itemCount: _messages.length,
                separatorBuilder: (_, __) => const Divider(
                  height: 1,
                  indent: 76,
                  color: _C.border,
                ),
                itemBuilder: (context, index) {
                  final msg = _messages[index];
                  return _buildMessageItem(msg);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMessageItem(_Message msg) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 头像
          Stack(
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: _C.creamTop,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Center(
                  child: Text(msg.avatar, style: const TextStyle(fontSize: 28)),
                ),
              ),
              if (msg.unread)
                Positioned(
                  top: 0,
                  right: 0,
                  child: Container(
                    width: 14,
                    height: 14,
                    decoration: const BoxDecoration(
                      color: _C.unreadDot,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(width: 14),
          // 内容
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        msg.name,
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight:
                              msg.unread ? FontWeight.w700 : FontWeight.w600,
                          color: _C.ink,
                        ),
                      ),
                    ),
                    Text(
                      msg.time,
                      style: TextStyle(
                        fontSize: 13,
                        color: msg.unread ? _C.brick : _C.grey99,
                        fontWeight:
                            msg.unread ? FontWeight.w500 : FontWeight.w400,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        msg.preview,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 15,
                          color: msg.unread ? _C.graphite : _C.grey99,
                        ),
                      ),
                    ),
                    if (msg.badge != null) ...[
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 7, vertical: 2),
                        decoration: BoxDecoration(
                          color: _C.unreadDot,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          msg.badge!,
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: _C.white,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
