import 'package:flutter/material.dart';

class AntiFraudPage extends StatelessWidget {
  const AntiFraudPage({super.key});

  static const _tips = [
    {
      'title': '警惕"保健品"骗局',
      'content': '不轻信免费体检、专家讲座等推销手段。购买保健品请到正规药店或医院。',
      'icon': Icons.health_and_safety,
    },
    {
      'title': '谨防"冒充公检法"诈骗',
      'content': '公检法机关不会通过电话要求转账。接到此类电话请立即挂断并报警。',
      'icon': Icons.policy,
    },
    {
      'title': '不点击陌生链接',
      'content': '短信、微信中的陌生链接不要点击，可能含有病毒或钓鱼网站。',
      'icon': Icons.link_off,
    },
    {
      'title': '保护个人信息',
      'content': '不向陌生人透露身份证号、银行卡号、验证码等敏感信息。',
      'icon': Icons.lock,
    },
    {
      'title': '警惕"中奖"通知',
      'content': '天上不会掉馅饼。所有要求先交钱再领奖的都是诈骗。',
      'icon': Icons.card_giftcard,
    },
    {
      'title': '核实"亲友求助"',
      'content': '收到亲友借钱、转账的消息，务必通过电话或视频核实身份。',
      'icon': Icons.phone_callback,
    },
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('反诈科普'),
        backgroundColor: Colors.teal.shade50,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // 顶部警示
          Card(
            color: Colors.red.shade50,
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Row(
                children: [
                  const Icon(Icons.warning_amber, color: Colors.red, size: 32),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('提高警惕，防范诈骗',
                            style: theme.textTheme.titleMedium?.copyWith(
                              color: Colors.red.shade800,
                              fontWeight: FontWeight.bold,
                            )),
                        const SizedBox(height: 4),
                        Text('遇到可疑情况请拨打 110',
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: Colors.red.shade600,
                            )),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // 风险检测模拟
          Card(
            color: theme.colorScheme.primaryContainer,
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.security, color: Colors.teal),
                      const SizedBox(width: 8),
                      Text('安全小贴士',
                          style: theme.textTheme.titleMedium
                              ?.copyWith(fontWeight: FontWeight.bold)),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '以下是常见的养老诈骗类型，请务必了解并提高警惕。',
                    style: theme.textTheme.bodyMedium,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // 防骗知识卡片列表
          ..._tips.map((tip) => Card(
                margin: const EdgeInsets.only(bottom: 12),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: Colors.teal.withAlpha(26),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(tip['icon'] as IconData,
                            color: Colors.teal, size: 24),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(tip['title'] as String,
                                style: theme.textTheme.titleSmall
                                    ?.copyWith(fontWeight: FontWeight.bold)),
                            const SizedBox(height: 6),
                            Text(tip['content'] as String,
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  color: theme.colorScheme.onSurfaceVariant,
                                )),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              )),
        ],
      ),
    );
  }
}
