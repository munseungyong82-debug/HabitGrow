import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_auth/firebase_auth.dart';

final mainTabIndexProvider = NotifierProvider<MainTabNotifier, int>(MainTabNotifier.new);

class MainTabNotifier extends Notifier<int> {
  @override
  int build() {
    // 이미 로그인된 사용자는 습관 홈(탭 1)으로 바로 진입, 미로그인 사용자는 시작/로그인(탭 0)으로 진입
    final user = FirebaseAuth.instance.currentUser;
    return user != null ? 1 : 0;
  }

  void setTab(int index) {
    state = index;
  }
}
