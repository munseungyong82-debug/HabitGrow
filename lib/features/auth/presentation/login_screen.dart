import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:habit_party/features/auth/data/auth_repository.dart';
import 'package:habit_party/features/auth/presentation/email_login_screen.dart';
import 'package:habit_party/core/presentation/terms_screen.dart';
import 'package:habit_party/core/constants/terms_constants.dart';
import 'package:habit_party/l10n/app_localizations.dart';
import 'package:habit_party/core/presentation/locale_provider.dart';
import 'package:habit_party/core/presentation/main_tab_provider.dart';
import 'package:habit_party/main.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  bool _isLoading = false;

  Future<void> _handleGoogleSignIn() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final credential = await ref.read(authRepositoryProvider).signInWithGoogle();
      if (credential == null) {
        // 사용자가 구글 로그인 창을 닫았거나 취소한 경우
        if (mounted) {
          setState(() {
            _isLoading = false;
          });
        }
        return;
      }

      // 로그인 성공 시 홈 탭(인덱스 1)으로 이동
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
        ref.read(mainTabIndexProvider.notifier).setTab(1);
        if (Navigator.canPop(context)) {
          Navigator.pop(context);
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('구글 로그인 실패: $e'),
            backgroundColor: Colors.redAccent,
            duration: const Duration(seconds: 4),
          ),
        );
      }
    }
  }

  void _handleLogout() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF171721),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('로그아웃', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        content: const Text('정말로 로그아웃 하시겠습니까?', style: TextStyle(color: Colors.white70)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('취소', style: TextStyle(color: Colors.white38)),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(ctx);
              await ref.read(authRepositoryProvider).signOut();
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('로그아웃되었습니다.')),
                );
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFE5D5B5),
              foregroundColor: Colors.black,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
            child: const Text('로그아웃', style: TextStyle(fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  void _showLanguageSelector(BuildContext context, WidgetRef ref) {
    final locales = [
      {'code': 'ko', 'name': '한국어 (Korean)'},
      {'code': 'en', 'name': 'English'},
      {'code': 'ja', 'name': '日本語 (Japanese)'},
      {'code': 'zh', 'name': '中文 (Chinese Simplified)'},
      {'code': 'es', 'name': 'Español (Spanish)'},
    ];

    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF171721),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 16.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Padding(
                  padding: EdgeInsets.only(bottom: 16.0),
                  child: Text('Select Language', style: TextStyle(color: Colors.white54, fontWeight: FontWeight.bold)),
                ),
                ...locales.map((loc) {
                  return ListTile(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 24),
                    title: Text(loc['name']!, style: const TextStyle(color: Colors.white, fontSize: 16)),
                    trailing: ref.watch(localeProvider).languageCode == loc['code']
                        ? const Icon(Icons.check, color: Color(0xFFE5D5B5))
                        : null,
                    onTap: () {
                      ref.read(localeProvider.notifier).setLocale(loc['code']!);
                      Navigator.pop(ctx);
                    },
                  );
                }),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final authState = ref.watch(authStateProvider);
    final currentUser = authState.value;
    final isLoggedIn = currentUser != null;
    
    return Scaffold(
      backgroundColor: const Color(0xFF0D0D1A),
      body: Stack(
        children: [
          Positioned.fill(
            child: Image.asset(
              'assets/images/bg.jpg',
              fit: BoxFit.cover,
            ),
          ),
          
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.black.withOpacity(0.3),
                    const Color(0xFF0D0D1A).withOpacity(0.92),
                  ],
                ),
              ),
            ),
          ),

          SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) {
                return SingleChildScrollView(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(minHeight: constraints.maxHeight),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24.0),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.end,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          const SizedBox(height: 24),
                          
                          // 앱 대표 로고
                          Center(
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(24),
                              child: Image.asset(
                                'assets/images/logo.jpg',
                                width: 120,
                                height: 120,
                                fit: BoxFit.cover,
                              ),
                            ),
                          ),
                          const SizedBox(height: 20),
                          
                          // 언어 변경 버튼
                          Align(
                            alignment: Alignment.center,
                            child: OutlinedButton.icon(
                              onPressed: () => _showLanguageSelector(context, ref),
                              icon: const Icon(Icons.language, size: 20),
                              label: Text('${l10n.languageSetting} : ${l10n.languageCode}', style: const TextStyle(fontWeight: FontWeight.bold)),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: const Color(0xFFE5D5B5),
                                side: const BorderSide(color: Color(0xFFE5D5B5)),
                                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(24),
                                ),
                              ),
                            ),
                          ),
                          
                          const SizedBox(height: 20),

                          if (isLoggedIn) ...[
                            // 로그인된 상태일 때의 화면
                            Text(
                              '${currentUser.displayName ?? currentUser.email?.split('@').first ?? '회원'}님, ${l10n.loginGreeting}',
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                                height: 1.3,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              currentUser.email ?? '',
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                color: Color(0xFFE5D5B5),
                                fontSize: 14,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            const SizedBox(height: 12),
                            Text(
                              l10n.loginSubGreeting,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                color: Colors.white70,
                                fontSize: 15,
                              ),
                            ),
                            const SizedBox(height: 36),

                            // 오늘의 습관 시작하기 (홈 탭으로 이동)
                            SizedBox(
                              height: 52,
                              child: ElevatedButton.icon(
                                onPressed: () {
                                  ref.read(mainTabIndexProvider.notifier).setTab(1);
                                },
                                icon: const Icon(Icons.rocket_launch, size: 22),
                                label: const Text('오늘의 습관 시작하기', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFFE5D5B5),
                                  foregroundColor: Colors.black,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  elevation: 0,
                                ),
                              ),
                            ),
                            const SizedBox(height: 12),

                            // 로그아웃 버튼
                            SizedBox(
                              height: 52,
                              child: OutlinedButton.icon(
                                onPressed: _handleLogout,
                                icon: const Icon(Icons.logout, size: 20),
                                label: Text(l10n.logout, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: Colors.white70,
                                  side: const BorderSide(color: Colors.white24),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                              ),
                            ),
                          ] else ...[
                            // 로그인되지 않은 상태일 때의 화면
                            Text(
                              l10n.loginGreeting,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 28,
                                fontWeight: FontWeight.bold,
                                height: 1.3,
                              ),
                            ),
                            const SizedBox(height: 12),
                            Text(
                              l10n.loginSubGreeting,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                color: Colors.white70,
                                fontSize: 16,
                              ),
                            ),
                            const SizedBox(height: 36),
                            
                            // Apple 로그인 버튼
                            ElevatedButton.icon(
                              onPressed: () {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(content: Text('Apple 로그인 기능은 추후 지원됩니다.')),
                                );
                              },
                              icon: const Icon(Icons.apple, size: 24),
                              label: Text(l10n.loginApple, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.black,
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(vertical: 16),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  side: const BorderSide(color: Colors.white38),
                                ),
                                elevation: 0,
                              ),
                            ),
                            const SizedBox(height: 12),

                            // Google 로그인 버튼 (실제 연동)
                            ElevatedButton(
                              onPressed: _isLoading ? null : _handleGoogleSignIn,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.white,
                                foregroundColor: Colors.black87,
                                disabledBackgroundColor: Colors.white70,
                                padding: const EdgeInsets.symmetric(vertical: 12),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                elevation: 0,
                              ),
                              child: _isLoading
                                  ? const SizedBox(
                                      height: 24,
                                      width: 24,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2.5,
                                        color: Colors.black87,
                                      ),
                                    )
                                  : Row(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        const Icon(Icons.g_mobiledata, size: 32),
                                        const SizedBox(width: 4),
                                        Text(
                                          l10n.loginGoogle,
                                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                                        ),
                                      ],
                                    ),
                            ),
                            const SizedBox(height: 12),

                            // 이메일 로그인 버튼
                            ElevatedButton.icon(
                              onPressed: _isLoading
                                  ? null
                                  : () {
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(builder: (context) => const EmailLoginScreen()),
                                      );
                                    },
                              icon: const Icon(Icons.mail_outline, size: 22),
                              label: Text(l10n.loginEmail, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF171721),
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(vertical: 16),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  side: const BorderSide(color: Colors.white12),
                                ),
                                elevation: 0,
                              ),
                            ),
                          ],
                          
                          const SizedBox(height: 28),
                          
                          // 이용약관 및 개인정보처리방침
                          Center(
                            child: RichText(
                              textAlign: TextAlign.center,
                              text: TextSpan(
                                style: const TextStyle(color: Colors.white54, fontSize: 12),
                                children: [
                                  TextSpan(text: l10n.loginTermsPrefix),
                                  TextSpan(
                                    text: l10n.termsOfService,
                                    style: const TextStyle(
                                      decoration: TextDecoration.underline,
                                      color: Colors.white70,
                                    ),
                                    recognizer: TapGestureRecognizer()
                                      ..onTap = () {
                                        Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (context) => TermsScreen(
                                              title: l10n.termsOfService,
                                              content: getTermsOfServiceText(l10n.localeName),
                                            ),
                                          ),
                                        );
                                      },
                                  ),
                                  TextSpan(text: l10n.andText),
                                  TextSpan(
                                    text: l10n.privacyPolicy,
                                    style: const TextStyle(
                                      decoration: TextDecoration.underline,
                                      color: Colors.white70,
                                    ),
                                    recognizer: TapGestureRecognizer()
                                      ..onTap = () {
                                        Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (context) => TermsScreen(
                                              title: l10n.privacyPolicy,
                                              content: getPrivacyPolicyText(l10n.localeName),
                                            ),
                                          ),
                                        );
                                      },
                                  ),
                                  TextSpan(text: l10n.loginTermsSuffix),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 24),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
