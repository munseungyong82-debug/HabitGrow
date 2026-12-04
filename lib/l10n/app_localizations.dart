import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_es.dart';
import 'app_localizations_ja.dart';
import 'app_localizations_ko.dart';
import 'app_localizations_zh.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('es'),
    Locale('ja'),
    Locale('ko'),
    Locale('zh'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In ko, this message translates to:
  /// **'해빗그로우'**
  String get appTitle;

  /// No description provided for @languageCode.
  ///
  /// In ko, this message translates to:
  /// **'한국어'**
  String get languageCode;

  /// No description provided for @settings.
  ///
  /// In ko, this message translates to:
  /// **'설정'**
  String get settings;

  /// No description provided for @languageSetting.
  ///
  /// In ko, this message translates to:
  /// **'언어 (Language)'**
  String get languageSetting;

  /// No description provided for @logout.
  ///
  /// In ko, this message translates to:
  /// **'로그아웃'**
  String get logout;

  /// No description provided for @editProfile.
  ///
  /// In ko, this message translates to:
  /// **'내 정보 수정'**
  String get editProfile;

  /// No description provided for @appLock.
  ///
  /// In ko, this message translates to:
  /// **'앱 잠금 (비밀번호 설정)'**
  String get appLock;

  /// No description provided for @pushNoti.
  ///
  /// In ko, this message translates to:
  /// **'푸시 알림'**
  String get pushNoti;

  /// No description provided for @termsOfService.
  ///
  /// In ko, this message translates to:
  /// **'이용약관'**
  String get termsOfService;

  /// No description provided for @privacyPolicy.
  ///
  /// In ko, this message translates to:
  /// **'개인정보 처리방침'**
  String get privacyPolicy;

  /// No description provided for @loginGreeting.
  ///
  /// In ko, this message translates to:
  /// **'반갑습니다!'**
  String get loginGreeting;

  /// No description provided for @loginSubGreeting.
  ///
  /// In ko, this message translates to:
  /// **'매일의 습관이 자라, 미래의 내가 되다'**
  String get loginSubGreeting;

  /// No description provided for @loginApple.
  ///
  /// In ko, this message translates to:
  /// **'Apple로 시작하기'**
  String get loginApple;

  /// No description provided for @loginGoogle.
  ///
  /// In ko, this message translates to:
  /// **'Google로 시작하기'**
  String get loginGoogle;

  /// No description provided for @loginEmail.
  ///
  /// In ko, this message translates to:
  /// **'이메일로 시작하기'**
  String get loginEmail;

  /// No description provided for @loginTermsPrefix.
  ///
  /// In ko, this message translates to:
  /// **'로그인 시 '**
  String get loginTermsPrefix;

  /// No description provided for @loginTermsSuffix.
  ///
  /// In ko, this message translates to:
  /// **'에 동의하게 됩니다.'**
  String get loginTermsSuffix;

  /// No description provided for @andText.
  ///
  /// In ko, this message translates to:
  /// **' 및 '**
  String get andText;

  /// No description provided for @startTab.
  ///
  /// In ko, this message translates to:
  /// **'시작'**
  String get startTab;

  /// No description provided for @homeTab.
  ///
  /// In ko, this message translates to:
  /// **'홈'**
  String get homeTab;

  /// No description provided for @exploreTab.
  ///
  /// In ko, this message translates to:
  /// **'탐색'**
  String get exploreTab;

  /// No description provided for @partyTab.
  ///
  /// In ko, this message translates to:
  /// **'파티'**
  String get partyTab;

  /// No description provided for @myTab.
  ///
  /// In ko, this message translates to:
  /// **'마이'**
  String get myTab;

  /// No description provided for @exploreTitle.
  ///
  /// In ko, this message translates to:
  /// **'탐색 마켓 🛒'**
  String get exploreTitle;

  /// No description provided for @exploreSubtitle.
  ///
  /// In ko, this message translates to:
  /// **'현재 진행 가능한 챌린지'**
  String get exploreSubtitle;

  /// No description provided for @categoryPopular.
  ///
  /// In ko, this message translates to:
  /// **'인기'**
  String get categoryPopular;

  /// No description provided for @categoryHealth.
  ///
  /// In ko, this message translates to:
  /// **'건강/운동'**
  String get categoryHealth;

  /// No description provided for @categoryStudy.
  ///
  /// In ko, this message translates to:
  /// **'학습/독서'**
  String get categoryStudy;

  /// No description provided for @categoryMental.
  ///
  /// In ko, this message translates to:
  /// **'멘탈케어'**
  String get categoryMental;

  /// No description provided for @participating.
  ///
  /// In ko, this message translates to:
  /// **'명 참여 중'**
  String get participating;

  /// No description provided for @deleteWarningTitle.
  ///
  /// In ko, this message translates to:
  /// **'삭제 경고'**
  String get deleteWarningTitle;

  /// No description provided for @deleteWarningContent.
  ///
  /// In ko, this message translates to:
  /// **'정말 이 챌린지를 마켓에서 삭제하시겠습니까?'**
  String get deleteWarningContent;

  /// No description provided for @cancel.
  ///
  /// In ko, this message translates to:
  /// **'취소'**
  String get cancel;

  /// No description provided for @delete.
  ///
  /// In ko, this message translates to:
  /// **'삭제'**
  String get delete;

  /// No description provided for @noChallenges.
  ///
  /// In ko, this message translates to:
  /// **'아직 등록된 챌린지가 없습니다.'**
  String get noChallenges;

  /// No description provided for @noChallengesAdmin.
  ///
  /// In ko, this message translates to:
  /// **'이 카테고리에 등록된 챌린지가 없습니다.\n우측 상단 + 버튼을 눌러 DB에 생성해보세요!'**
  String get noChallengesAdmin;

  /// No description provided for @emailLoginTitle.
  ///
  /// In ko, this message translates to:
  /// **'이메일 로그인'**
  String get emailLoginTitle;

  /// No description provided for @emailLabel.
  ///
  /// In ko, this message translates to:
  /// **'이메일'**
  String get emailLabel;

  /// No description provided for @emailHint.
  ///
  /// In ko, this message translates to:
  /// **'이메일을 입력하세요'**
  String get emailHint;

  /// No description provided for @passwordLabel.
  ///
  /// In ko, this message translates to:
  /// **'비밀번호'**
  String get passwordLabel;

  /// No description provided for @passwordHint.
  ///
  /// In ko, this message translates to:
  /// **'비밀번호를 입력하세요'**
  String get passwordHint;

  /// No description provided for @loginButton.
  ///
  /// In ko, this message translates to:
  /// **'로그인'**
  String get loginButton;

  /// No description provided for @signupButton.
  ///
  /// In ko, this message translates to:
  /// **'회원가입'**
  String get signupButton;

  /// No description provided for @emailPasswordEmptyError.
  ///
  /// In ko, this message translates to:
  /// **'이메일과 비밀번호를 입력해주세요.'**
  String get emailPasswordEmptyError;

  /// No description provided for @loginFailError.
  ///
  /// In ko, this message translates to:
  /// **'로그인 실패: '**
  String get loginFailError;

  /// No description provided for @settingsSectionDisplay.
  ///
  /// In ko, this message translates to:
  /// **'디스플레이 & 보안'**
  String get settingsSectionDisplay;

  /// No description provided for @settingsDarkMode.
  ///
  /// In ko, this message translates to:
  /// **'다크모드 (화면 테마)'**
  String get settingsDarkMode;

  /// No description provided for @settingsDarkModeSub.
  ///
  /// In ko, this message translates to:
  /// **'어두운 테마를 사용합니다.'**
  String get settingsDarkModeSub;

  /// No description provided for @settingsAppLockSub.
  ///
  /// In ko, this message translates to:
  /// **'앱 실행 시 생체 인식을 요구합니다.'**
  String get settingsAppLockSub;

  /// No description provided for @settingsPushNotifications.
  ///
  /// In ko, this message translates to:
  /// **'푸시 알림 수신'**
  String get settingsPushNotifications;

  /// No description provided for @settingsPushNotiSub.
  ///
  /// In ko, this message translates to:
  /// **'챌린지 인증 시간 및 파티 소식 알림'**
  String get settingsPushNotiSub;

  /// No description provided for @settingsSectionAccount.
  ///
  /// In ko, this message translates to:
  /// **'계정 관리'**
  String get settingsSectionAccount;

  /// No description provided for @settingsDeleteAccount.
  ///
  /// In ko, this message translates to:
  /// **'회원 탈퇴'**
  String get settingsDeleteAccount;

  /// No description provided for @settingsVersionInfo.
  ///
  /// In ko, this message translates to:
  /// **'버전 정보'**
  String get settingsVersionInfo;

  /// No description provided for @logoutConfirm.
  ///
  /// In ko, this message translates to:
  /// **'정말로 로그아웃 하시겠습니까?'**
  String get logoutConfirm;

  /// No description provided for @deleteAccountConfirm.
  ///
  /// In ko, this message translates to:
  /// **'정말로 탈퇴하시겠습니까?'**
  String get deleteAccountConfirm;

  /// No description provided for @deleteAccountWarning.
  ///
  /// In ko, this message translates to:
  /// **'모든 성장 포인트와 챌린지 기록이 영구적으로 삭제되며 복구할 수 없습니다.'**
  String get deleteAccountWarning;

  /// No description provided for @deleteAccountBtn.
  ///
  /// In ko, this message translates to:
  /// **'탈퇴하기'**
  String get deleteAccountBtn;

  /// No description provided for @appInfo.
  ///
  /// In ko, this message translates to:
  /// **'이용 안내'**
  String get appInfo;

  /// No description provided for @selectLanguage.
  ///
  /// In ko, this message translates to:
  /// **'언어 선택'**
  String get selectLanguage;

  /// No description provided for @deleteFailed.
  ///
  /// In ko, this message translates to:
  /// **'탈퇴 실패: 앱을 껐다가 다시 로그인한 직후 시도해주세요.'**
  String get deleteFailed;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'es', 'ja', 'ko', 'zh'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
    case 'ja':
      return AppLocalizationsJa();
    case 'ko':
      return AppLocalizationsKo();
    case 'zh':
      return AppLocalizationsZh();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
