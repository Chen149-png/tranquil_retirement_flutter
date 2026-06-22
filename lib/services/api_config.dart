/// API 配置文件
/// 生产环境请将敏感信息移至环境变量或远程配置服务
/// 
/// 方式一：通过 --dart-define 编译参数注入
///   flutter run --dart-define=SUPABASE_URL=xxx --dart-define=SUPABASE_ANON_KEY=xxx --dart-define=ZHIPU_API_KEY=xxx
///
/// 方式二：创建 lib/services/api_config_secret.dart（已加入 .gitignore）
///   class ApiConfigSecret {
///     static const supabaseUrl = 'xxx';
///     static const supabaseAnonKey = 'xxx';
///     static const zhipuApiKey = 'xxx';
///   }
class ApiConfig {
  // Supabase 配置
  static const String supabaseUrl =
      String.fromEnvironment('SUPABASE_URL',
          defaultValue: 'https://hceigpvmxpilijcvubtd.supabase.co');

  static const String supabaseAnonKey =
      String.fromEnvironment('SUPABASE_ANON_KEY',
          defaultValue: 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImhjZWlncHZteHBpbGlqY3Z1YnRkIiwicm9sZSI6ImFub24iLCJpYXQiOjE3ODAzODQ2MTYsImV4cCI6MjA5NTk2MDYxNn0.2rDa10a1MpUV_AwM6_mjcDIbbyloqTG-LXPfCoIm0o0');

  // 智谱 AI 配置
  static const String zhipuApiKey =
      String.fromEnvironment('ZHIPU_API_KEY',
          defaultValue: 'e795d6378c8149a898ac9fbdb7f39ad9.WlHVjEnk499FdgQg');
}
