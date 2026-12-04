import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:habitgrow/features/challenge/presentation/calendar_screen.dart';
import 'package:habitgrow/features/challenge/presentation/notification_screen.dart';
import 'package:habitgrow/features/challenge/presentation/challenge_detail_screen.dart';
import 'package:habitgrow/features/verification/presentation/verification_screen.dart';
import 'package:habitgrow/features/home/domain/user_challenge.dart';
import 'package:habitgrow/features/home/data/user_challenge_repository.dart';

IconData getIconFromCode(int codePoint) {
  switch (codePoint) {
    case 0xe6e8: return Icons.wb_sunny;
    case 0xe6a5: return Icons.water_drop;
    case 0xe3e0: return Icons.menu_book;
    case 0xe2bb: return Icons.fitness_center;
    case 0xe197: return Icons.create;
    default: return Icons.star;
  }
}

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  @override
  Widget build(BuildContext context) {
    final today = DateTime.now();
    final dateStr = DateFormat('MM월 dd일 EEEE', 'ko_KR').format(today);
    
    final habitsAsync = ref.watch(todayHabitsProvider);

    return Scaffold(
      backgroundColor: const Color(0xFF0D0D1A),
      body: SafeArea(
        child: habitsAsync.when(
          data: (habits) {
            // 완료율 계산
            final completedCount = habits.where((h) => h.isCompletedToday == true).length;
            final totalCount = habits.length;
            final completionRate = totalCount == 0 ? 0.0 : completedCount / totalCount;

            return CustomScrollView(
              slivers: [
                // 상단 앱바 & 날짜
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              dateStr,
                              style: const TextStyle(color: Colors.white54, fontSize: 14),
                            ),
                            const SizedBox(height: 4),
                            const Text(
                              '오늘의 습관',
                              style: TextStyle(
                                fontSize: 28,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                        Row(
                          children: [
                            IconButton(
                              icon: const Icon(Icons.calendar_today, color: Colors.white),
                              onPressed: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(builder: (context) => const CalendarScreen()),
                                );
                              },
                            ),
                            IconButton(
                              icon: const Icon(Icons.notifications_none, color: Colors.white),
                              onPressed: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(builder: (context) => const NotificationScreen()),
                                );
                              },
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                
                // 요일 스트립 캘린더 (UI Only)
                SliverToBoxAdapter(
                  child: _buildDateStrip(today),
                ),
                
                const SliverToBoxAdapter(child: SizedBox(height: 24)),
                
                // 대시보드 요약 카드
                SliverToBoxAdapter(
                  child: _buildProgressDashboard(completionRate, completedCount, totalCount),
                ),
                
                const SliverToBoxAdapter(child: SizedBox(height: 32)),
                
                // 진행 중인 챌린지 리스트 헤더
                const SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: 24.0),
                    child: Text(
                      '나의 습관 목록',
                      style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white),
                    ),
                  ),
                ),
                
                const SliverToBoxAdapter(child: SizedBox(height: 16)),
                
                // 리스트
                if (habits.isEmpty)
                  const SliverToBoxAdapter(
                    child: Padding(
                      padding: EdgeInsets.all(24.0),
                      child: Center(
                        child: Text(
                          '아직 참여 중인 습관이 없습니다.\n새로운 습관의 씨앗을 심어보세요! 🌱',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: Colors.white54, height: 1.5),
                        ),
                      ),
                    ),
                  )
                else
                  SliverPadding(
                    padding: const EdgeInsets.symmetric(horizontal: 24.0),
                    sliver: SliverList(
                      delegate: SliverChildBuilderDelegate(
                        (context, index) {
                          final habit = habits[index];
                          return _buildHabitCard(habit);
                        },
                        childCount: habits.length,
                      ),
                    ),
                  ),
                
                const SliverToBoxAdapter(child: SizedBox(height: 80)), // 하단 여백
              ],
            );
          },
          loading: () => const Center(child: CircularProgressIndicator(color: Color(0xFFE5D5B5))),
          error: (err, stack) => Center(child: Text('데이터를 불러오지 못했습니다.', style: const TextStyle(color: Colors.white))),
        ),
      ),
    );
  }

  Widget _buildDateStrip(DateTime today) {
    // 임시 주간 캘린더 (오늘 기준 앞뒤 3일)
    return SizedBox(
      height: 80,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: 7,
        itemBuilder: (context, index) {
          final date = today.subtract(Duration(days: 3 - index));
          final isToday = index == 3;
          final dayStr = DateFormat('E', 'ko_KR').format(date);
          final dateNum = DateFormat('d').format(date);

          return Container(
            width: 55,
            margin: const EdgeInsets.symmetric(horizontal: 6),
            decoration: BoxDecoration(
              color: isToday ? const Color(0xFFE5D5B5) : const Color(0xFF1E1E2C),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: isToday ? const Color(0xFFE5D5B5) : Colors.white12,
              ),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  dayStr,
                  style: TextStyle(
                    color: isToday ? Colors.black87 : Colors.white54,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  dateNum,
                  style: TextStyle(
                    color: isToday ? Colors.black : Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Map<String, dynamic> _getGrowthStage(double rate) {
    if (rate >= 1.0) {
      return {
        'stage': 4,
        'title': '울창한 숲',
        'badge': '4단계: 숲 (Forest)',
        'emoji': '🌲',
        'sub': '오늘의 습관이 우거진 숲을 이루었어요! 🌲✨',
        'color': const Color(0xFF4CAF50),
      };
    } else if (rate >= 0.7) {
      return {
        'stage': 3,
        'title': '풍성한 나무',
        'badge': '3단계: 나무 (Tree)',
        'emoji': '🌳',
        'sub': '단단하고 푸른 나무로 무럭무럭 자라났어요! 🌳',
        'color': const Color(0xFF81C784),
      };
    } else if (rate >= 0.3) {
      return {
        'stage': 2,
        'title': '초록빛 새싹',
        'badge': '2단계: 새싹 (Sprout)',
        'emoji': '🌿',
        'sub': '초록빛 새싹이 힘차게 돋아났어요! 🌿',
        'color': const Color(0xFFAED581),
      };
    } else {
      return {
        'stage': 1,
        'title': '잠재력의 씨앗',
        'badge': '1단계: 씨앗 (Seed)',
        'emoji': '🌱',
        'sub': '습관의 씨앗에 매일 실천의 물을 주세요! 🌱',
        'color': const Color(0xFFE5D5B5),
      };
    }
  }

  Widget _buildProgressDashboard(double completionRate, int completed, int total) {
    final stageInfo = _getGrowthStage(completionRate);
    final currentStage = stageInfo['stage'] as int;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24.0),
      child: Container(
        padding: const EdgeInsets.all(22),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFF2A2A3D), Color(0xFF161622)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: (stageInfo['color'] as Color).withOpacity(0.3), width: 1.2),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.35),
              blurRadius: 12,
              offset: const Offset(0, 6),
            )
          ],
        ),
        child: Column(
          children: [
            // 상단: 타이틀 & 성장 단계 뱃지
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: const [
                    Icon(Icons.eco, color: Color(0xFFE5D5B5), size: 18),
                    SizedBox(width: 6),
                    Text(
                      '해빗 트리 성장 여정',
                      style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: (stageInfo['color'] as Color).withOpacity(0.2),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: stageInfo['color'] as Color, width: 1),
                  ),
                  child: Text(
                    stageInfo['badge'] as String,
                    style: TextStyle(
                      color: stageInfo['color'] as Color,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),

            // 중간: 성장 비주얼 & 프로그레스
            Row(
              children: [
                // 성장 비주얼 서클 (이모지 + 퍼센트)
                SizedBox(
                  width: 76,
                  height: 76,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      CircularProgressIndicator(
                        value: completionRate,
                        strokeWidth: 7,
                        backgroundColor: Colors.white12,
                        color: stageInfo['color'] as Color,
                      ),
                      Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              stageInfo['emoji'] as String,
                              style: const TextStyle(fontSize: 26),
                            ),
                            Text(
                              '${(completionRate * 100).toInt()}%',
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 11,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 20),
                // 상세 설명
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        stageInfo['title'] as String,
                        style: const TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        stageInfo['sub'] as String,
                        style: const TextStyle(color: Colors.white70, fontSize: 12, height: 1.3),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        '총 $total개 중 $completed개 완료 💧',
                        style: const TextStyle(color: Color(0xFFE5D5B5), fontSize: 12, fontWeight: FontWeight.w600),
                      ),
                    ],
                  ),
                ),
              ],
            ),

            const SizedBox(height: 20),
            // 하단: 씨앗 → 새싹 → 나무 → 숲 단계별 미니 로드맵
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.25),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _buildStageNode('씨앗', '🌱', 1, currentStage),
                  _buildStageConnector(1, currentStage),
                  _buildStageNode('새싹', '🌿', 2, currentStage),
                  _buildStageConnector(2, currentStage),
                  _buildStageNode('나무', '🌳', 3, currentStage),
                  _buildStageConnector(3, currentStage),
                  _buildStageNode('숲', '🌲', 4, currentStage),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStageNode(String label, String emoji, int stageNum, int currentStage) {
    final isActive = currentStage >= stageNum;
    final isCurrent = currentStage == stageNum;

    return Column(
      children: [
        Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: isCurrent
                ? const Color(0xFFE5D5B5)
                : (isActive ? const Color(0xFF4CAF50).withOpacity(0.3) : Colors.white10),
            border: Border.all(
              color: isCurrent
                  ? Colors.white
                  : (isActive ? const Color(0xFF4CAF50) : Colors.white24),
              width: isCurrent ? 2 : 1,
            ),
          ),
          alignment: Alignment.center,
          child: Text(
            emoji,
            style: const TextStyle(fontSize: 16),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(
            color: isCurrent ? Colors.white : (isActive ? Colors.white70 : Colors.white38),
            fontSize: 11,
            fontWeight: isCurrent ? FontWeight.bold : FontWeight.normal,
          ),
        ),
      ],
    );
  }

  Widget _buildStageConnector(int beforeStage, int currentStage) {
    final isPassed = currentStage > beforeStage;
    return Expanded(
      child: Container(
        height: 2,
        margin: const EdgeInsets.only(bottom: 18),
        color: isPassed ? const Color(0xFF4CAF50) : Colors.white12,
      ),
    );
  }

  Widget _buildHabitCard(UserChallenge habit) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => ChallengeDetailScreen(
            challengeId: habit.challengeId,
            title: habit.title,
            stakedPoints: habit.stakedPoints,
          )),
        );
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: const Color(0xFF1E1E2C),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: Colors.white12),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.2),
              blurRadius: 10,
              offset: const Offset(0, 5),
            )
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                color: habit.isCompletedToday ? const Color(0xFFE5D5B5).withOpacity(0.2) : const Color(0xFF2A2A3D),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Icon(
                getIconFromCode(habit.iconCodePoint),
                color: habit.isCompletedToday ? const Color(0xFFE5D5B5) : Colors.white54,
                size: 32,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    habit.category,
                    style: const TextStyle(color: Color(0xFFE5D5B5), fontSize: 12, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    habit.title,
                    style: TextStyle(
                      color: habit.isCompletedToday ? Colors.white70 : Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      decoration: habit.isCompletedToday ? TextDecoration.lineThrough : null,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Icon(
                        habit.isCompletedToday ? Icons.check_circle : Icons.eco,
                        size: 14,
                        color: const Color(0xFFE5D5B5),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        habit.isCompletedToday ? "오늘 인증 완료 (+100 P)" : "인증 시 +100 P 성장 포인트",
                        style: const TextStyle(color: Colors.white70, fontSize: 12),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            GestureDetector(
              onTap: () {
                if (!habit.isCompletedToday) {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => VerificationScreen(
                        challengeId: habit.challengeId,
                        challengeTitle: habit.title,
                      ),
                    ),
                  );
                }
              },
              child: Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: habit.isCompletedToday ? const Color(0xFFE5D5B5) : Colors.transparent,
                  border: Border.all(
                    color: habit.isCompletedToday ? const Color(0xFFE5D5B5) : Colors.white24,
                    width: 2,
                  ),
                ),
                child: habit.isCompletedToday
                    ? const Icon(Icons.check, color: Colors.black, size: 24)
                    : null,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
