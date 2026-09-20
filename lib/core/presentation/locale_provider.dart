import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'dart:ui' as ui;

// 현재 언어 상태를 관리하는 Notifier
final localeProvider = NotifierProvider<LocaleNotifier, Locale>(LocaleNotifier.new);

class LocaleNotifier extends Notifier<Locale> {
  // 지원하는 모든 언어 코드 목록 (한국어, 영어, 일본어, 중국어 간체, 스페인어)
  static const supportedLocales = ['ko', 'en', 'ja', 'zh', 'es'];

  @override
  Locale build() {
    final systemLocale = ui.PlatformDispatcher.instance.locale.languageCode;
    // 기기 언어가 지원 목록에 있으면 해당 언어, 없으면 영어 기본
    if (supportedLocales.contains(systemLocale)) {
      return Locale(systemLocale);
    }
    return const Locale('en');
  }

  // 특정 언어로 변경
  void setLocale(String languageCode) {
    if (supportedLocales.contains(languageCode)) {
      state = Locale(languageCode);
    }
  }
}
