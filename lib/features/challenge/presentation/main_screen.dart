import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:habit_party/l10n/app_localizations.dart';
import 'package:habit_party/core/presentation/main_tab_provider.dart';
import 'package:habit_party/features/auth/presentation/login_screen.dart';
import 'package:habit_party/features/home/presentation/home_screen.dart';
import 'package:habit_party/features/challenge/presentation/explore_screen.dart';
import 'package:habit_party/features/challenge/presentation/party_screen.dart';
import 'package:habit_party/features/profile/presentation/my_page_screen.dart';
import 'package:habit_party/features/verification/presentation/verification_screen.dart';

class MainScreen extends ConsumerWidget {
  const MainScreen({super.key});

  static const List<Widget> _screens = [
    LoginScreen(),       // [0] 시작 및 로그인 화면 (메인 타이틀)
    HomeScreen(),        // [1] 홈 화면
    ExploreScreen(),     // [2] 탐색 마켓
    PartyScreen(),       // [3] 파티
    MyPageScreen(),      // [4] 마이페이지
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentIndex = ref.watch(mainTabIndexProvider);
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: const Color(0xFF0D0D1A),
      body: IndexedStack(
        index: currentIndex.clamp(0, _screens.length - 1),
        children: _screens,
      ),
      bottomNavigationBar: BottomNavigationBar(
        backgroundColor: const Color(0xFF171721),
        type: BottomNavigationBarType.fixed,
        selectedItemColor: const Color(0xFFE5D5B5),
        unselectedItemColor: Colors.white38,
        selectedFontSize: 12,
        unselectedFontSize: 11,
        currentIndex: currentIndex.clamp(0, _screens.length - 1),
        onTap: (index) {
          ref.read(mainTabIndexProvider.notifier).setTab(index);
        },
        items: [
          BottomNavigationBarItem(
            icon: const Icon(Icons.stars_rounded),
            activeIcon: const Icon(Icons.stars),
            label: l10n.startTab,
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.home_outlined),
            activeIcon: const Icon(Icons.home_filled),
            label: l10n.homeTab,
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.explore_outlined),
            activeIcon: const Icon(Icons.explore),
            label: l10n.exploreTab,
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.group_outlined),
            activeIcon: const Icon(Icons.group),
            label: l10n.partyTab,
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.person_outline),
            activeIcon: const Icon(Icons.person),
            label: l10n.myTab,
          ),
        ],
      ),
      // 플로팅 액션 버튼 (홈 화면[1]에서만 표시)
      floatingActionButton: currentIndex == 1
          ? FloatingActionButton(
              backgroundColor: const Color(0xFFE5D5B5),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const VerificationScreen(
                    challengeId: 'dummy_id',
                    challengeTitle: '아침 7시 기상 챌린지',
                  )),
                );
              },
              child: const Icon(Icons.camera_alt, color: Colors.black),
            )
          : null,
    );
  }
}
