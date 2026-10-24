import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:habit_party/features/auth/data/auth_repository.dart';
import 'package:habit_party/features/auth/presentation/email_login_screen.dart';
import 'package:habit_party/features/challenge/presentation/main_screen.dart';
import 'package:habit_party/core/presentation/terms_screen.dart';
import 'package:habit_party/core/constants/terms_constants.dart';
import 'package:habit_party/l10n/app_localizations.dart';
import 'package:habit_party/core/presentation/locale_provider.dart';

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

      // 로그인 성공 시 메인 화면으로 즉시 이동
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (context) => const MainScreen()),
          (route) => false,
        );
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
                    const Color(0xFF0D0D1A).withOpacity(0.9),
                  ],
                ),
              ),
            ),
          ),

          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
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
                  const SizedBox(height: 24),
                  
                  Align(
                    alignment: Alignment.center,
                    child: OutlinedButton.icon(
                      onPressed: () => _showLanguageSelector(context, ref),
                      icon: const Icon(Icons.language, size: 20),
                      label: Text('${l10n.languageSetting} : ${l10n.languageCode}', style: const TextStyle(fontWeight: FontWeight.bold)),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: const Color(0xFFE5D5B5),
                        side: const BorderSide(color: Color(0xFFE5D5B5)),
                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(24),
                        ),
                      ),
                    ),
                  ),
                  
                  const SizedBox(height: 24),
                  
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
                  const SizedBox(height: 48),
                  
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
                  
                  const SizedBox(height: 32),
                  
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
                  const SizedBox(height: 48),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
