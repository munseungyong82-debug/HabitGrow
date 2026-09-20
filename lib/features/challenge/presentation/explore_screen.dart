import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:habit_party/core/models/challenge_model.dart';
import 'package:habit_party/features/challenge/presentation/challenge_detail_screen.dart';
import 'package:habit_party/features/challenge/data/challenge_provider.dart';
import 'package:habit_party/features/profile/data/user_provider.dart';
import 'package:habit_party/l10n/app_localizations.dart';

class ExploreScreen extends ConsumerWidget {
  const ExploreScreen({super.key});

  // DB가 비어있을 때 관리자가 초기 챌린지들을 심어넣는 함수
  Future<void> _seedInitialData(BuildContext context) async {
    final firestore = FirebaseFirestore.instance;
    final dummyData = [
      {'title': '아침 7시 미라클 모닝 기상', 'subtitle': '매일 아침 시계 인증', 'category': '건강/운동', 'deposit': 10000, 'duration': '2주', 'participantsCount': 1240, 'isPartyMode': false},
      {'title': '하루 2리터 물 마시기', 'subtitle': '투명한 물컵 사진 인증', 'category': '건강/운동', 'deposit': 5000, 'duration': '1주', 'participantsCount': 890, 'isPartyMode': true},
      {'title': '매일 30분 독서하기', 'subtitle': '첫 페이지와 타이머 캡처', 'category': '학습/독서', 'deposit': 15000, 'duration': '3주', 'participantsCount': 450, 'isPartyMode': false},
      {'title': '하루 1시간 코딩 공부', 'subtitle': '개발 에디터 화면 캡처', 'category': '학습/독서', 'deposit': 20000, 'duration': '4주', 'participantsCount': 320, 'isPartyMode': true},
      {'title': '하루 10분 명상하기', 'subtitle': '명상 앱 종료 화면 캡처', 'category': '멘탈케어', 'deposit': 5000, 'duration': '2주', 'participantsCount': 2100, 'isPartyMode': false},
    ];

    for (var data in dummyData) {
      await firestore.collection('challenges').add(data);
    }
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('초기 데이터가 DB에 등록되었습니다.')));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final selectedCategory = ref.watch(selectedCategoryProvider);
    final challengesAsync = ref.watch(challengesStreamProvider);
    final filteredChallenges = ref.watch(filteredChallengesProvider);
    
    // 현재 유저 정보 확인
    final currentUser = ref.watch(currentUserStreamProvider).value;
    final isAdmin = currentUser?.isAdmin ?? false; // 관리자 여부 체크

    return SafeArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.all(24.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(l10n.exploreTitle, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white)),
                // 관리자일 경우에만 초기 데이터 생성 버튼 노출
                if (isAdmin)
                  IconButton(
                    icon: const Icon(Icons.add_circle_outline, color: Colors.white54),
                    tooltip: 'DB에 초기 챌린지 생성하기',
                    onPressed: () => _seedInitialData(context),
                  ),
              ],
            ),
          ),
          
          // 태그 필터 영역
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Row(
              children: [
                _buildTag(ref, '🔥 ${l10n.categoryPopular}', selectedCategory),
                _buildTag(ref, '🏃‍♂️ ${l10n.categoryHealth}', selectedCategory),
                _buildTag(ref, '📚 ${l10n.categoryStudy}', selectedCategory),
                _buildTag(ref, '🧘‍♀️ ${l10n.categoryMental}', selectedCategory),
              ],
            ),
          ),
          const SizedBox(height: 24),
          
          // 챌린지 리스트 영역
          Expanded(
            child: challengesAsync.when(
              loading: () => const Center(child: CircularProgressIndicator(color: Color(0xFFE5D5B5))),
              error: (err, stack) => Center(child: Text('Error: $err', style: const TextStyle(color: Colors.red))),
              data: (_) {
                if (filteredChallenges.isEmpty) {
                  return Center(
                    child: Text(
                      isAdmin 
                        ? l10n.noChallengesAdmin
                        : l10n.noChallenges,
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Colors.white54),
                    ),
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  itemCount: filteredChallenges.length,
                  itemBuilder: (context, index) {
                    final challenge = filteredChallenges[index];
                    return _buildChallengeItem(context, challenge, isAdmin, l10n);
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTag(WidgetRef ref, String text, String selectedCategory) {
    final isSelected = text == selectedCategory;
    return GestureDetector(
      onTap: () {
        ref.read(selectedCategoryProvider.notifier).setCategory(text);
      },
      child: Container(
        margin: const EdgeInsets.only(right: 8),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFFE5D5B5) : const Color(0xFF171721),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: isSelected ? Colors.transparent : Colors.white12),
        ),
        child: Text(
          text, 
          style: TextStyle(
            color: isSelected ? Colors.black : Colors.white, 
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal
          ),
        ),
      ),
    );
  }

  Widget _buildChallengeItem(BuildContext context, ChallengeModel challenge, bool isAdmin, AppLocalizations l10n) {
    return GestureDetector(
      onTap: () {
        Navigator.push(context, MaterialPageRoute(builder: (context) => ChallengeDetailScreen(
          challengeId: challenge.id,
          title: challenge.title,
          stakedPoints: challenge.deposit,
        )));
      },
      onLongPress: isAdmin ? () {
        // [관리자 전용] 길게 누르면 삭제하는 기능
        showDialog(
          context: context,
          builder: (ctx) => AlertDialog(
            backgroundColor: const Color(0xFF171721),
            title: Text(l10n.deleteWarningTitle, style: const TextStyle(color: Colors.redAccent)),
            content: Text('${challenge.title}\n\n${l10n.deleteWarningContent}', style: const TextStyle(color: Colors.white70)),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: Text(l10n.cancel, style: const TextStyle(color: Colors.white38)),
              ),
              TextButton(
                onPressed: () async {
                  Navigator.pop(ctx);
                  await FirebaseFirestore.instance.collection('challenges').doc(challenge.id).delete();
                },
                child: Text(l10n.delete, style: const TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold)),
              ),
            ],
          ),
        );
      } : null,
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: const Color(0xFF171721),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.white12),
        ),
        child: Row(
          children: [
            Container(
              width: 60, height: 60,
              decoration: BoxDecoration(
                gradient: const LinearGradient(colors: [Color(0xFF2C2C54), Color(0xFF474787)]),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(Icons.local_fire_department, color: Colors.amber),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(challenge.title, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
                  const SizedBox(height: 4),
                  Text(challenge.subtitle, style: const TextStyle(color: Colors.white54, fontSize: 12)),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Text('참가비 ${challenge.deposit} P', style: const TextStyle(color: Color(0xFFE5D5B5), fontSize: 12, fontWeight: FontWeight.bold)),
                      const Spacer(),
                      Text('${challenge.participantsCount}${l10n.participating}', style: const TextStyle(color: Colors.white38, fontSize: 12)),
                    ],
                  )
                ],
              ),
            )
          ],
        ),
      ),
    );
  }
}
