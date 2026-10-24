// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Japanese (`ja`).
class AppLocalizationsJa extends AppLocalizations {
  AppLocalizationsJa([String locale = 'ja']) : super(locale);

  @override
  String get appTitle => 'トゥイナウ(ToItNow)';

  @override
  String get languageCode => '日本語';

  @override
  String get settings => '設定';

  @override
  String get languageSetting => '言語 (Language)';

  @override
  String get logout => 'ログアウト';

  @override
  String get editProfile => 'プロフィール編集';

  @override
  String get appLock => 'アプリロック (パスワード)';

  @override
  String get pushNoti => 'プッシュ通知';

  @override
  String get termsOfService => '利用規約';

  @override
  String get privacyPolicy => 'プライバシーポリシー';

  @override
  String get loginGreeting => 'ようこそ！';

  @override
  String get loginSubGreeting => '習慣を作って、報酬を受け取りましょう';

  @override
  String get loginApple => 'Appleで続ける';

  @override
  String get loginGoogle => 'Googleで続ける';

  @override
  String get loginEmail => 'メールで続ける';

  @override
  String get loginTermsPrefix => 'ログインすることで、';

  @override
  String get loginTermsSuffix => 'に同意したことになります。';

  @override
  String get andText => ' および ';

  @override
  String get startTab => 'スタート';

  @override
  String get homeTab => 'ホーム';

  @override
  String get exploreTab => '検索';

  @override
  String get partyTab => 'パーティ';

  @override
  String get myTab => 'マイページ';

  @override
  String get exploreTitle => '検索マーケット 🛒';

  @override
  String get exploreSubtitle => '現在参加可能なチャレンジ';

  @override
  String get categoryPopular => '人気';

  @override
  String get categoryHealth => '健康/運動';

  @override
  String get categoryStudy => '学習/読書';

  @override
  String get categoryMental => 'メンタルケア';

  @override
  String get participating => '名 参加中';

  @override
  String get deleteWarningTitle => '削除の警告';

  @override
  String get deleteWarningContent => '本当にこのチャレンジをマーケットから削除しますか？';

  @override
  String get cancel => 'キャンセル';

  @override
  String get delete => '削除';

  @override
  String get noChallenges => 'まだ登録されたチャレンジはありません。';

  @override
  String get noChallengesAdmin =>
      'このカテゴリに登録されたチャレンジはありません。\n右上の + ボタンを押してDBに作成してください！';

  @override
  String get emailLoginTitle => 'メールログイン';

  @override
  String get emailLabel => 'メールアドレス';

  @override
  String get emailHint => 'メールアドレスを入力してください';

  @override
  String get passwordLabel => 'パスワード';

  @override
  String get passwordHint => 'パスワードを入力してください';

  @override
  String get loginButton => 'ログイン';

  @override
  String get signupButton => '新規登録';

  @override
  String get emailPasswordEmptyError => 'メールアドレスとパスワードを入力してください。';

  @override
  String get loginFailError => 'ログイン失敗: ';

  @override
  String get settingsSectionDisplay => 'ディスプレイとセキュリティ';

  @override
  String get settingsDarkMode => 'ダークモード (テーマ)';

  @override
  String get settingsDarkModeSub => 'ダークテーマを使用します。';

  @override
  String get settingsAppLockSub => 'アプリ起動時に生体認証を要求します。';

  @override
  String get settingsPushNotifications => 'プッシュ通知の受信';

  @override
  String get settingsPushNotiSub => 'チャレンジの認証時間とパーティのお知らせ';

  @override
  String get settingsSectionAccount => 'アカウント管理';

  @override
  String get settingsDeleteAccount => '退会する';

  @override
  String get settingsVersionInfo => 'バージョン情報';

  @override
  String get logoutConfirm => '本当にログアウトしますか？';

  @override
  String get deleteAccountConfirm => '本当に退会しますか？';

  @override
  String get deleteAccountWarning => 'すべての預金とチャレンジの記録が永久に削除され、復元できません。';

  @override
  String get deleteAccountBtn => '退会';

  @override
  String get appInfo => 'ご利用案内';

  @override
  String get selectLanguage => '言語を選択';

  @override
  String get deleteFailed => '失敗: アプリを再起動し、再度ログインしてからお試しください。';
}
