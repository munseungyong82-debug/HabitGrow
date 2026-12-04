// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'HabitGrow';

  @override
  String get languageCode => 'English';

  @override
  String get settings => 'Settings';

  @override
  String get languageSetting => 'Language';

  @override
  String get logout => 'Log Out';

  @override
  String get editProfile => 'Edit Profile';

  @override
  String get appLock => 'App Lock (Passcode)';

  @override
  String get pushNoti => 'Push Notifications';

  @override
  String get termsOfService => 'Terms of Service';

  @override
  String get privacyPolicy => 'Privacy Policy';

  @override
  String get loginGreeting => 'Welcome!';

  @override
  String get loginSubGreeting => 'Plant habits, harvest growth';

  @override
  String get loginApple => 'Continue with Apple';

  @override
  String get loginGoogle => 'Continue with Google';

  @override
  String get loginEmail => 'Continue with Email';

  @override
  String get loginTermsPrefix => 'By logging in, you agree to our ';

  @override
  String get loginTermsSuffix => '.';

  @override
  String get andText => ' and ';

  @override
  String get startTab => 'Start';

  @override
  String get homeTab => 'Home';

  @override
  String get exploreTab => 'Explore';

  @override
  String get partyTab => 'Party';

  @override
  String get myTab => 'My Page';

  @override
  String get exploreTitle => 'Explore Market 🛒';

  @override
  String get exploreSubtitle => 'Challenges available now';

  @override
  String get categoryPopular => 'Popular';

  @override
  String get categoryHealth => 'Health/Fitness';

  @override
  String get categoryStudy => 'Study/Reading';

  @override
  String get categoryMental => 'Mental Care';

  @override
  String get participating => ' participating';

  @override
  String get deleteWarningTitle => 'Delete Warning';

  @override
  String get deleteWarningContent =>
      'Are you sure you want to delete this challenge from the market?';

  @override
  String get cancel => 'Cancel';

  @override
  String get delete => 'Delete';

  @override
  String get noChallenges => 'No challenges registered yet.';

  @override
  String get noChallengesAdmin =>
      'No challenges in this category.\nPress the + button on the top right to create one!';

  @override
  String get emailLoginTitle => 'Email Login';

  @override
  String get emailLabel => 'Email';

  @override
  String get emailHint => 'Enter your email';

  @override
  String get passwordLabel => 'Password';

  @override
  String get passwordHint => 'Enter your password';

  @override
  String get loginButton => 'Login';

  @override
  String get signupButton => 'Sign Up';

  @override
  String get emailPasswordEmptyError => 'Please enter both email and password.';

  @override
  String get loginFailError => 'Login failed: ';

  @override
  String get settingsSectionDisplay => 'Display & Security';

  @override
  String get settingsDarkMode => 'Dark Mode (Theme)';

  @override
  String get settingsDarkModeSub => 'Use the dark theme.';

  @override
  String get settingsAppLockSub => 'Require biometrics to open the app.';

  @override
  String get settingsPushNotifications => 'Push Notifications';

  @override
  String get settingsPushNotiSub => 'Reminders for challenges and party news';

  @override
  String get settingsSectionAccount => 'Account Management';

  @override
  String get settingsDeleteAccount => 'Delete Account';

  @override
  String get settingsVersionInfo => 'Version Info';

  @override
  String get logoutConfirm => 'Are you sure you want to log out?';

  @override
  String get deleteAccountConfirm =>
      'Are you sure you want to delete your account?';

  @override
  String get deleteAccountWarning =>
      'All growth points and challenge records will be permanently deleted and cannot be recovered.';

  @override
  String get deleteAccountBtn => 'Delete Account';

  @override
  String get appInfo => 'App Information';

  @override
  String get selectLanguage => 'Select Language';

  @override
  String get deleteFailed =>
      'Failed to delete: Please restart the app and log in again.';
}
