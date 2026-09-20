import 'package:flutter/material.dart';
import 'package:habit_party/l10n/app_localizations.dart';
import 'package:habit_party/features/home/presentation/home_screen.dart';
import 'package:habit_party/features/verification/presentation/verification_screen.dart';
import 'package:habit_party/features/profile/presentation/my_page_screen.dart';
import 'package:habit_party/features/challenge/presentation/party_screen.dart';
import 'package:habit_party/features/challenge/presentation/explore_screen.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _currentIndex = 0;

  final List<Widget> _screens = [
    const HomeScreen(), // 분리된 홈 화면 연결
    const ExploreScreen(),
    const PartyScreen(),
    const MyPageScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0D0D1A),
      body: _screens[_currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        backgroundColor: const Color(0xFF171721),
        type: BottomNavigationBarType.fixed,
        selectedItemColor: const Color(0xFFE5D5B5),
        unselectedItemColor: Colors.white38,
        currentIndex: _currentIndex,
        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        items: [
          BottomNavigationBarItem(
            icon: const Icon(Icons.home_filled),
            label: AppLocalizations.of(context)!.homeTab,
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.explore),
            label: AppLocalizations.of(context)!.exploreTab,
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.group),
            label: AppLocalizations.of(context)!.partyTab,
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.person),
            label: AppLocalizations.of(context)!.myTab,
          ),
        ],
      ),
      // 플로팅 액션 버튼 (인증하기 바로가기)
      floatingActionButton: _currentIndex == 0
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
