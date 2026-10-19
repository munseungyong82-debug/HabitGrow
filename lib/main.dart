import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:habit_party/l10n/app_localizations.dart';
import 'firebase_options.dart';
import 'package:habit_party/features/auth/presentation/login_screen.dart';
import 'package:habit_party/features/challenge/presentation/main_screen.dart';
import 'package:habit_party/core/presentation/theme_provider.dart';
import 'package:habit_party/core/presentation/locale_provider.dart';
import 'package:habit_party/features/challenge/data/seed_data.dart'; // 시드 데이터 임포트

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // 1. 앱 화면을 0.1초 만에 즉시 띄워서 아이콘 멈춤(스플래시 프리징) 방지
  runApp(const ProviderScope(child: HabitPartyApp()));

  // 2. 부가 작업(FCM 토큰, 시드 데이터)은 백그라운드에서 비동기로 실행
  _initBackgroundTasks();
}

void _initBackgroundTasks() async {
  try {
    FirebaseMessaging messaging = FirebaseMessaging.instance;
    NotificationSettings settings = await messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );
    print('User granted permission: ${settings.authorizationStatus}');
    
    final token = await messaging.getToken().timeout(const Duration(seconds: 5));
    print('FCM Token: $token');
  } catch (e) {
    print('FCM 초기화 오류: $e');
  }

  try {
    await seedChallenges().timeout(const Duration(seconds: 5));
  } catch (e) {
    print('시드 데이터 생성 오류 (무시 가능): $e');
  }
}

// 파이어베이스의 로그인 상태를 실시간으로 감시하는 Provider
final authStateProvider = StreamProvider<User?>((ref) {
  return FirebaseAuth.instance.authStateChanges();
});

class HabitPartyApp extends ConsumerWidget {
  const HabitPartyApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // 테마 설정 및 언어 상태 구독
    final themeMode = ref.watch(themeModeProvider);
    final locale = ref.watch(localeProvider);
    
    // 자동 로그인(Auth State) 감지
    final authState = ref.watch(authStateProvider);

    return MaterialApp(
      title: 'Habit Party',
      debugShowCheckedModeBanner: false,
      themeMode: themeMode,
      locale: locale,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
      theme: ThemeData.light().copyWith(
        scaffoldBackgroundColor: const Color(0xFFF5F5F7),
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.white,
          foregroundColor: Colors.black87,
          elevation: 0,
        ),
      ),
      darkTheme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: const Color(0xFF0D0D1A),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF171721),
          foregroundColor: Colors.white,
          elevation: 0,
        ),
      ),
      home: authState.when(
        data: (user) {
          if (user != null) {
            return const MainScreen(); // 이미 로그인된 기록이 있으면 즉시 홈 화면으로 패스!
          }
          return const LoginScreen(); // 로그아웃 상태면 로그인 화면 띄우기
        },
        loading: () => const Scaffold(
          backgroundColor: Color(0xFF0D0D1A),
          body: Center(child: CircularProgressIndicator(color: Color(0xFFE5D5B5))),
        ),
        error: (error, stackTrace) => Scaffold(body: Center(child: Text('Error: $error'))),
      ),
    );
  }
}
