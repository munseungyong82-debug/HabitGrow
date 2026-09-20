import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:habit_party/features/challenge/presentation/calendar_screen.dart';
import 'package:habit_party/features/challenge/presentation/notification_screen.dart';
import 'package:habit_party/features/challenge/presentation/challenge_detail_screen.dart';
import 'package:habit_party/features/verification/presentation/verification_screen.dart';
import 'package:habit_party/features/home/domain/user_challenge.dart';
import 'package:habit_party/features/home/data/user_challenge_repository.dart';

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
                      '나의 파티 목록',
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
                          '아직 참여 중인 파티가 없습니다.\n파티 탭에서 새로운 습관을 찾아보세요!',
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

  Widget _buildProgressDashboard(double completionRate, int completed, int total) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24.0),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFF2A2A3D), Color(0xFF171721)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.3),
              blurRadius: 10,
              offset: const Offset(0, 5),
            )
          ],
        ),
        child: Row(
          children: [
            // 원형 프로그레스
            SizedBox(
              width: 70,
              height: 70,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  CircularProgressIndicator(
                    value: completionRate,
                    strokeWidth: 8,
                    backgroundColor: Colors.white12,
                    color: const Color(0xFFE5D5B5),
                  ),
                  Center(
                    child: Text(
                      '\${(completionRate * 100).toInt()}%',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 24),
            // 텍스트 정보
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    '오늘의 달성 현황',
                    style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '총 $total개 중 $completed개 완료!\n조금만 더 힘내세요 🔥',
                    style: const TextStyle(color: Colors.white70, fontSize: 13, height: 1.4),
                  ),
                ],
              ),
            ),
          ],
        ),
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
                      const Icon(Icons.monetization_on, size: 14, color: Colors.amber),
                      const SizedBox(width: 4),
                      Text("${habit.stakedPoints}P 예치중", style: const TextStyle(color: Colors.white70, fontSize: 12)),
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
