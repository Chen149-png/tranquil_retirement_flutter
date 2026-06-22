# 颐养知行 (Tranquil Retirement) - Flutter 版

智慧养老辅助应用，支持长辈端和子女端双角色系统。

## 功能

- **紧急求助**：一键获取位置并发送短信/拨打电话给紧急联系人
- **用药提醒**：设置用药时间和药品名称
- **亲情语音**：录制和播放亲情语音消息
- **位置守护**：设置家庭地址，监控安全区域（地理围栏）
- **反诈科普**：养老防骗知识展示
- **健康记录**：记录血压和心率数据
- **家庭绑定**：长辈和子女通过6位绑定码关联
- **子女看板**：子女端查看长辈位置、健康数据、AI查询

## 技术栈

- **框架**: Flutter 3.x
- **状态管理**: Provider
- **后端**: Supabase (PostgreSQL)
- **本地存储**: SharedPreferences

## 快速开始

### 1. 配置 Supabase

1. 前往 [Supabase](https://supabase.com) 注册并创建项目
2. 在 SQL Editor 中运行项目根目录的 `supabase_init.sql`
3. 获取项目的 `URL` 和 `anon key`
4. 编辑 `lib/services/supabase_service.dart`，替换：
   ```dart
   static const _url = 'YOUR_SUPABASE_URL';
   static const _anonKey = 'YOUR_SUPABASE_ANON_KEY';
   ```

### 2. 安装依赖

```bash
flutter pub get
```

### 3. 运行

```bash
flutter run
```

### 4. 构建 iOS

```bash
flutter build ios
```

然后在 Xcode 中打开 `ios/Runner.xcworkspace` 进行 Archive 打包。

## 项目结构

```
lib/
├── main.dart                    # 应用入口
├── models/                      # 数据模型
│   ├── emergency_contact.dart
│   ├── family_binding.dart
│   ├── health_record.dart
│   ├── home_location.dart
│   └── medicine_reminder.dart
├── providers/                   # Provider 状态管理
│   ├── app_provider.dart        # 全局状态（角色切换等）
│   ├── emergency_provider.dart  # 紧急联系人
│   ├── health_provider.dart     # 健康记录
│   ├── location_provider.dart   # 位置守护
│   └── medicine_provider.dart   # 用药提醒
├── services/                    # 服务层
│   ├── local_storage_service.dart  # SharedPreferences
│   └── supabase_service.dart       # Supabase API
└── pages/
    ├── home_page.dart           # 主页（底部导航 + 角色路由）
    ├── elder/                   # 长辈端页面
    │   ├── elder_home_tab.dart
    │   ├── elder_health_tab.dart
    │   └── elder_profile_tab.dart
    ├── child/                   # 子女端页面
    │   └── child_dashboard_tab.dart
    └── shared/                  # 共享页面
        ├── anti_fraud_page.dart
        ├── emergency_contact_page.dart
        ├── emergency_page.dart
        ├── family_bind_page.dart
        ├── family_voice_page.dart
        ├── health_record_page.dart
        ├── home_location_page.dart
        ├── location_guard_page.dart
        └── medicine_remind_page.dart
```

## 与原 Android 项目的对应关系

| Android (Kotlin) | Flutter (Dart) |
|:--|:--|
| Bmob SDK | Supabase |
| SharedPreferences + Gson | SharedPreferences |
| DataRepository | Provider (各 xxxProvider) |
| EmergencyActivity | EmergencyPage |
| MedicineRemindActivity | MedicineRemindPage |
| FamilyVoiceActivity | FamilyVoicePage |
| LocationGuardActivity | LocationGuardPage |
| AntiFraudActivity | AntiFraudPage |
| HealthRecordActivity | HealthRecordPage |
| EmergencyContactActivity | EmergencyContactPage |
| HomeLocationActivity | HomeLocationPage |
| FamilyBindActivity | FamilyBindPage |
| ChildDashboardFragment | ChildDashboardTab |
| HomeFragment | ElderHomeTab |
| HealthFragment | ElderHealthTab |
| ProfileFragment | ElderProfileTab |
