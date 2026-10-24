import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:habit_party/l10n/app_localizations.dart';
import 'package:habit_party/core/presentation/locale_provider.dart';
import 'package:habit_party/core/presentation/terms_screen.dart';
import 'package:habit_party/core/constants/terms_constants.dart';
import 'package:habit_party/core/presentation/theme_provider.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:habit_party/features/auth/data/auth_repository.dart';
import 'package:habit_party/features/auth/presentation/login_screen.dart';
import 'package:habit_party/features/profile/presentation/edit_profile_screen.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  bool _isAppLockEnabled = false;
  bool _isNotificationEnabled = true;

  // 로그아웃 로직
  void _handleLogout() async {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Theme.of(context).appBarTheme.backgroundColor,
        title: Text('로그아웃', style: TextStyle(color: isDark ? Colors.white : Colors.black87)),
        content: Text('정말로 로그아웃 하시겠습니까?', style: TextStyle(color: isDark ? Colors.white70 : Colors.black54)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text('취소', style: TextStyle(color: isDark ? Colors.white38 : Colors.black38)),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(ctx);
              await ref.read(authRepositoryProvider).signOut();
              if (mounted) {
                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(builder: (context) => const LoginScreen()),
                  (route) => false,
                );
              }
            },
            child: const Text('로그아웃', style: TextStyle(color: Color(0xFFE5D5B5))),
          ),
        ],
      ),
    );
  }

  // 회원 탈퇴 로직
  void _handleDeleteAccount() async {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Theme.of(context).appBarTheme.backgroundColor,
        title: const Text('회원 탈퇴', style: TextStyle(color: Colors.redAccent)),
        content: Text('정말로 탈퇴하시겠습니까?\n모든 예치금과 챌린지 기록이 영구적으로 삭제되며 복구할 수 없습니다.', style: TextStyle(color: isDark ? Colors.white70 : Colors.black54)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text('취소', style: TextStyle(color: isDark ? Colors.white38 : Colors.black38)),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(ctx);
              try {
                await ref.read(authRepositoryProvider).deleteAccount();
                if (mounted) {
                  Navigator.pushAndRemoveUntil(
                    context,
                    MaterialPageRoute(builder: (context) => const LoginScreen()),
                    (route) => false,
                  );
                }
              } catch (e) {
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('탈퇴 실패: 앱을 껐다가 다시 로그인한 직후 시도해주세요.')),
                  );
                }
              }
            },
            child: const Text('탈퇴하기', style: TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  void _showLanguageSelector(BuildContext context) {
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
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final themeMode = ref.watch(themeModeProvider);
    final l10n = AppLocalizations.of(context)!; // 번역본 불러오기

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: Theme.of(context).appBarTheme.backgroundColor,
        elevation: 0,
        iconTheme: Theme.of(context).appBarTheme.iconTheme,
        title: Text(l10n.settings, style: TextStyle(color: Theme.of(context).appBarTheme.foregroundColor, fontWeight: FontWeight.bold)),
      ),
      body: ListView(
        children: [
          const SizedBox(height: 16),
          _buildSectionTitle(l10n.settingsSectionDisplay), // 디스플레이 & 보안
          _buildSwitchTile(
            title: l10n.settingsDarkMode,
            subtitle: l10n.settingsDarkModeSub,
            icon: Icons.dark_mode,
            value: themeMode == ThemeMode.dark,
            onChanged: (val) {
              ref.read(themeModeProvider.notifier).toggleTheme(val);
            },
            isDark: isDark,
          ),
          _buildSwitchTile(
            title: l10n.appLock,
            subtitle: l10n.settingsAppLockSub,
            icon: Icons.lock_outline,
            value: _isAppLockEnabled,
            onChanged: (val) => setState(() => _isAppLockEnabled = val),
            isDark: isDark,
          ),
          Divider(color: isDark ? Colors.white12 : Colors.black12, height: 32),

          _buildSectionTitle(l10n.languageSetting),
          ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 24),
            leading: Icon(Icons.language, color: isDark ? Colors.white70 : Colors.black54),
            title: Text(l10n.languageSetting, style: TextStyle(color: isDark ? Colors.white : Colors.black87, fontSize: 16)),
            subtitle: Text(l10n.languageCode, style: const TextStyle(color: Color(0xFFE5D5B5), fontSize: 12)),
            trailing: Icon(Icons.chevron_right, color: isDark ? Colors.white38 : Colors.black26),
            onTap: () => _showLanguageSelector(context),
          ),
          Divider(color: isDark ? Colors.white12 : Colors.black12, height: 32),

          _buildSectionTitle(l10n.pushNoti),
          _buildSwitchTile(
            title: l10n.settingsPushNotifications,
            subtitle: l10n.settingsPushNotiSub,
            icon: Icons.notifications_active_outlined,
            value: _isNotificationEnabled,
            onChanged: (val) => setState(() => _isNotificationEnabled = val),
            isDark: isDark,
          ),
          Divider(color: isDark ? Colors.white12 : Colors.black12, height: 32),

          _buildSectionTitle(l10n.settingsSectionAccount),
          if (FirebaseAuth.instance.currentUser != null) ...[
            _buildListTile(
              title: l10n.editProfile, 
              icon: Icons.person_outline, 
              isDark: isDark,
              onTap: () {
                Navigator.push(context, MaterialPageRoute(builder: (context) => const EditProfileScreen()));
              }
            ),
            _buildListTile(title: l10n.logout, icon: Icons.logout, isDark: isDark, onTap: _handleLogout),
            _buildListTile(title: l10n.settingsDeleteAccount, icon: Icons.person_remove, isDestructive: true, isDark: isDark, onTap: _handleDeleteAccount),
          ] else ...[
            ListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 4),
              leading: const Icon(Icons.login, color: Color(0xFFE5D5B5)),
              title: const Text('로그인 / 회원가입', style: TextStyle(color: Color(0xFFE5D5B5), fontWeight: FontWeight.bold, fontSize: 16)),
              subtitle: Text('계정으로 로그인하여 데이터를 안전하게 동기화하세요.', style: TextStyle(color: isDark ? Colors.white54 : Colors.black54, fontSize: 12)),
              trailing: const Icon(Icons.chevron_right, color: Color(0xFFE5D5B5)),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const LoginScreen()),
                );
              },
            ),
          ],
          Divider(color: isDark ? Colors.white12 : Colors.black12, height: 32),

          _buildSectionTitle(l10n.appInfo),
          _buildListTile(
            title: l10n.termsOfService, 
            icon: Icons.description_outlined,
            isDark: isDark,
            onTap: () {
              Navigator.push(context, MaterialPageRoute(builder: (context) => TermsScreen(
                title: l10n.termsOfService,
                content: getTermsOfServiceText(l10n.localeName),
              )));
            },
          ),
          _buildListTile(
            title: l10n.privacyPolicy, 
            icon: Icons.privacy_tip_outlined,
            isDark: isDark,
            onTap: () {
              Navigator.push(context, MaterialPageRoute(builder: (context) => TermsScreen(
                title: l10n.privacyPolicy,
                content: getPrivacyPolicyText(l10n.localeName),
              )));
            },
          ),
          _buildListTile(title: l10n.settingsVersionInfo, icon: Icons.info_outline, trailingText: '1.0.0', isDark: isDark, onTap: () {}),
          const SizedBox(height: 32),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
      child: Text(
        title,
        style: const TextStyle(color: Color(0xFFE5D5B5), fontSize: 14, fontWeight: FontWeight.bold),
      ),
    );
  }

  Widget _buildSwitchTile({
    required String title,
    required String subtitle,
    required IconData icon,
    required bool value,
    required ValueChanged<bool> onChanged,
    required bool isDark,
  }) {
    return SwitchListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 24),
      secondary: Icon(icon, color: isDark ? Colors.white70 : Colors.black54),
      title: Text(title, style: TextStyle(color: isDark ? Colors.white : Colors.black87, fontSize: 16)),
      subtitle: Text(subtitle, style: TextStyle(color: isDark ? Colors.white38 : Colors.black38, fontSize: 12)),
      value: value,
      activeColor: const Color(0xFFE5D5B5),
      onChanged: onChanged,
    );
  }

  Widget _buildListTile({
    required String title,
    required IconData icon,
    String? trailingText,
    bool isDestructive = false,
    required bool isDark,
    required VoidCallback onTap,
  }) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 24),
      leading: Icon(icon, color: isDestructive ? Colors.redAccent : (isDark ? Colors.white70 : Colors.black54)),
      title: Text(
        title,
        style: TextStyle(color: isDestructive ? Colors.redAccent : (isDark ? Colors.white : Colors.black87), fontSize: 16),
      ),
      trailing: trailingText != null
          ? Text(trailingText, style: TextStyle(color: isDark ? Colors.white38 : Colors.black38))
          : Icon(Icons.chevron_right, color: isDark ? Colors.white38 : Colors.black26),
      onTap: onTap,
    );
  }
}
