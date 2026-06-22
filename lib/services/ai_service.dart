import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'api_config.dart';

/// 智谱 AI (GLM) 服务封装
class AiService {
  static const _baseUrl = 'https://open.bigmodel.cn/api/paas/v4/chat/completions';

  /// 调用智谱 GLM 模型，返回 AI 回复文本
  static Future<String> chat({
    required String userMessage,
    String model = 'glm-4-flash',
    List<Map<String, String>>? history,
  }) async {
    try {
      final messages = <Map<String, String>>[];

      messages.add({
        'role': 'system',
        'content': '你是"颐养知行"智慧养老助手的AI助手。'
            '你帮助子女查询长辈的健康数据、位置信息、紧急联系人等。'
            '回答要简洁、温暖、专业。',
      });

      if (history != null) {
        messages.addAll(history);
      }

      messages.add({
        'role': 'user',
        'content': userMessage,
      });

      final response = await http.post(
        Uri.parse(_baseUrl),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer ${ApiConfig.zhipuApiKey}',
        },
        body: jsonEncode({
          'model': model,
          'messages': messages,
          'max_tokens': 500,
          'temperature': 0.7,
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(utf8.decode(response.bodyBytes));
        return data['choices'][0]['message']['content']?.trim() ?? 'AI 暂未返回内容';
      } else {
        final errorBody = utf8.decode(response.bodyBytes);
        if (kDebugMode) {
          debugPrint('AiService: HTTP ${response.statusCode} - $errorBody');
        }
        return 'AI 服务暂不可用（状态码: ${response.statusCode}）';
      }
    } catch (e) {
      if (kDebugMode) {
        debugPrint('AiService: 调用异常 - $e');
      }
      return 'AI 服务连接失败，请检查网络后重试。';
    }
  }
}
