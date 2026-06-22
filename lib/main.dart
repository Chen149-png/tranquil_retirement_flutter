import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';
import 'providers/app_provider.dart';
import 'providers/auth_provider.dart';
import 'providers/health_provider.dart';
import 'providers/medicine_provider.dart';
import 'providers/emergency_provider.dart';
import 'providers/location_provider.dart';
import 'services/local_storage_service.dart';
import 'services/supabase_service.dart';
import 'services/notification_service.dart';
import 'pages/home_page.dart';
// import 'pages/login_page.dart'; // TODO: 恢复登录时取消注释

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await LocalStorageService.init();
  await SupabaseService.init();
  await NotificationService().init();
  // 请求通知权限
  NotificationService().requestPermissions();

  // 初始化各 Provider 并加载本地数据
  final authProvider = AuthProvider()..checkSession();
  final appProvider = AppProvider()..loadFromPrefs();
  final healthProvider = HealthProvider()..loadFromLocal();
  final medicineProvider = MedicineProvider()..loadFromLocal();
  final emergencyProvider = EmergencyProvider()..loadFromLocal();
  final locationProvider = LocationProvider()..loadFromLocal();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: authProvider),
        ChangeNotifierProvider.value(value: appProvider),
        ChangeNotifierProvider.value(value: healthProvider),
        ChangeNotifierProvider.value(value: medicineProvider),
        ChangeNotifierProvider.value(value: emergencyProvider),
        ChangeNotifierProvider.value(value: locationProvider),
      ],
      child: const TranquilRetirementApp(),
    ),
  );
}

class TranquilRetirementApp extends StatelessWidget {
  const TranquilRetirementApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '颐养知行',
      debugShowCheckedModeBanner: false,
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [
        Locale('zh', 'CN'),
        Locale('en', 'US'),
      ],
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF4CAF50),
          brightness: Brightness.light,
        ),
        useMaterial3: true,
        appBarTheme: const AppBarTheme(centerTitle: true, elevation: 0),
        cardTheme: CardThemeData(
          elevation: 2,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
      ),
      // TODO: 界面搭建完成后，取消注释下面代码恢复登录流程
      // home: Consumer<AuthProvider>(
      //   builder: (context, auth, _) {
      //     if (auth.isLoggedIn) {
      //       return const HomePage();
      //     }
      //     return const LoginPage();
      //   },
      // ),
      home: const HomePage(),
    );
  }
}
