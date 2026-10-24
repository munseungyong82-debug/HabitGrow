import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:habit_party/features/profile/presentation/settings_screen.dart';
import 'package:habit_party/features/profile/data/user_provider.dart';
import 'package:habit_party/features/store/presentation/store_screen.dart';
import 'package:habit_party/features/challenge/presentation/my_challenges_screen.dart';
import 'package:habit_party/features/profile/presentation/my_calendar_screen.dart';
import 'package:habit_party/features/payment/presentation/recharge_screen.dart';
import 'package:habit_party/features/payment/presentation/pro_subscription_screen.dart';
import 'package:habit_party/features/payment/presentation/point_history_screen.dart';
import 'package:habit_party/features/payment/presentation/refund_screen.dart';
import 'package:habit_party/features/auth/presentation/login_screen.dart';

class MyPageScreen extends ConsumerWidget {
  const MyPageScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // 실시간 유저 데이터 구독
    final userAsyncValue = ref.watch(currentUserStreamProvider);

    return Scaffold(
      backgroundColor: const Color(0xFF0D0D1A),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // 1. 상단 타이틀 및 설정 버튼 (로그인 여부와 무관하게 항상 표시!)
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    '마이페이지',
                    style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white),
                  ),
                  IconButton(
                    icon: const Icon(Icons.settings, color: Colors.white, size: 26),
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => const SettingsScreen()),
                      );
                    },
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // 본문 영역
              Expanded(
                child: userAsyncValue.when(
                  loading: () => const Center(child: CircularProgressIndicator(color: Color(0xFFE5D5B5))),
                  error: (error, stack) => Center(child: Text('에러 발생: $error', style: const TextStyle(color: Colors.red))),
                  data: (user) {
                    if (user == null) {
                      // 비로그인 상태일 때: 로그인 유도 카드 표시
                      return Center(
                        child: SingleChildScrollView(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Container(
                                width: 90,
                                height: 90,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: const Color(0xFF1E1E2C),
                                  border: Border.all(color: const Color(0xFFE5D5B5).withOpacity(0.5), width: 2),
                                ),
                                child: const Icon(Icons.person_outline, size: 48, color: Color(0xFFE5D5B5)),
                              ),
                              const SizedBox(height: 20),
                              const Text(
                                '로그인이 필요합니다',
                                style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
                              ),
                              const SizedBox(height: 8),
                              const Text(
                                '로그인하고 나만의 습관을 만들고\n다양한 보상과 파티에 참여해 보세요!',
                                textAlign: TextAlign.center,
                                style: TextStyle(color: Colors.white60, fontSize: 14, height: 1.4),
                              ),
                              const SizedBox(height: 28),
                              SizedBox(
                                width: double.infinity,
                                height: 52,
                                child: ElevatedButton.icon(
                                  onPressed: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(builder: (context) => const LoginScreen()),
                                    );
                                  },
                                  icon: const Icon(Icons.login, size: 20),
                                  label: const Text(
                                    '로그인 / 회원가입 하러 가기',
                                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                                  ),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: const Color(0xFFE5D5B5),
                                    foregroundColor: Colors.black,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    elevation: 0,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    }

                    // 로그인된 유저 내용
                    final level = (user.exp ~/ 100) + 1;
                    final expPercent = (user.exp % 100) / 100.0;

                    return SingleChildScrollView(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          // 2. 아바타 및 프로필 영역
                          Container(
                            padding: const EdgeInsets.all(20),
                            decoration: BoxDecoration(
                              color: const Color(0xFF1E1E2C),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(color: Colors.white12),
                            ),
                            child: Column(
                              children: [
                                Container(
                                  width: 100,
                                  height: 100,
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF2C2C54),
                                    shape: BoxShape.circle,
                                    border: Border.all(color: const Color(0xFFE5D5B5), width: 3),
                                  ),
                                  child: const Center(
                                    child: Icon(Icons.pets, size: 50, color: Colors.amber),
                                  ),
                                ),
                                const SizedBox(height: 16),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Text(user.nickname, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white)),
                                    const SizedBox(width: 8),
                                    const Icon(Icons.edit, size: 16, color: Colors.white38),
                                  ],
                                ),
                                const SizedBox(height: 4),
                                Text(user.email, style: const TextStyle(fontSize: 13, color: Colors.white54)),
                                const SizedBox(height: 12),
                                // 경험치 바
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Text('Lv. $level', style: const TextStyle(color: Color(0xFFE5D5B5), fontWeight: FontWeight.bold)),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: ClipRRect(
                                        borderRadius: BorderRadius.circular(10),
                                        child: LinearProgressIndicator(
                                          value: expPercent,
                                          minHeight: 10,
                                          backgroundColor: Colors.black26,
                                          color: const Color(0xFFE5D5B5),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Text('${(expPercent * 100).toInt()}%', style: const TextStyle(color: Colors.white70, fontSize: 12)),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 24),

                          // 2.5 프리미엄 PRO 구독 배너
                          Container(
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                colors: [Color(0xFFE5D5B5), Color(0xFFD4AF37)],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                              borderRadius: BorderRadius.circular(16),
                              boxShadow: [
                                BoxShadow(
                                  color: const Color(0xFFE5D5B5).withOpacity(0.2), 
                                  blurRadius: 15, 
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                            child: Material(
                              color: Colors.transparent,
                              child: InkWell(
                                borderRadius: BorderRadius.circular(16),
                                onTap: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) => const ProSubscriptionScreen(),
                                    ),
                                  );
                                },
                                child: Padding(
                                  padding: const EdgeInsets.all(16.0),
                                  child: Row(
                                    children: [
                                      const Icon(Icons.workspace_premium, color: Colors.black87, size: 40),
                                      const SizedBox(width: 16),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: const [
                                            Text('Habit Party PRO 👑', style: TextStyle(color: Colors.black87, fontSize: 16, fontWeight: FontWeight.bold)),
                                            SizedBox(height: 4),
                                            Text('광고 제거 · 무제한 챌린지 · AI 분석', style: TextStyle(color: Colors.black54, fontSize: 12, fontWeight: FontWeight.bold)),
                                          ],
                                        ),
                                      ),
                                      const Icon(Icons.chevron_right, color: Colors.black54),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 24),

                          // 3. 지갑(예치금/상금) 영역
                          Container(
                            padding: const EdgeInsets.all(20),
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                colors: [Color(0xFF2C2C54), Color(0xFF1E1E2C)],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Column(
                              children: [
                                Row(
                                  children: [
                                    const Icon(Icons.account_balance_wallet, color: Colors.white),
                                    const SizedBox(width: 8),
                                    const Text('내 지갑', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white)),
                                    const Spacer(),
                                    TextButton(
                                      onPressed: () {
                                        Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (context) => const RechargeScreen(),
                                          ),
                                        );
                                      },
                                      style: TextButton.styleFrom(
                                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                                        minimumSize: Size.zero,
                                        backgroundColor: Colors.white10,
                                      ),
                                      child: const Text('충전/환급', style: TextStyle(color: Colors.white, fontSize: 12)),
                                    ),
                                  ],
                                ),
                                const Divider(color: Colors.white12, height: 32),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                                  children: [
                                    _buildWalletItem('보유 예치금', '${user.points} P'),
                                    Container(width: 1, height: 40, color: Colors.white12),
                                    _buildWalletItem('누적 획득 상금', '0 P', isHighlight: true),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 32),

                          // 4. 메뉴 리스트
                          const Text('내 활동 및 스토어', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)),
                          const SizedBox(height: 16),
                          
                          _buildMenuListItem(context, Icons.receipt_long, '결제/이용 내역', null, onTap: () {
                            Navigator.push(context, MaterialPageRoute(builder: (context) => const PointHistoryScreen()));
                          }),
                          _buildMenuListItem(context, Icons.account_balance, '포인트 환급 신청', null, onTap: () {
                            Navigator.push(context, MaterialPageRoute(builder: (context) => RefundScreen(currentPoints: user.points)));
                          }),
                          _buildMenuListItem(context, Icons.storefront, '스토어 (아바타 / 부활권 구매)', 'New!', iconColor: Colors.amberAccent, onTap: () {
                            Navigator.push(context, MaterialPageRoute(builder: (context) => const StoreScreen()));
                          }),
                          _buildMenuListItem(context, Icons.library_books, '진행 중인 챌린지', null, onTap: () {
                            Navigator.push(context, MaterialPageRoute(builder: (context) => const MyChallengesScreen()));
                          }),
                          _buildMenuListItem(context, Icons.calendar_month, '나의 인증 캘린더', null, onTap: () {
                            Navigator.push(context, MaterialPageRoute(builder: (context) => const MyCalendarScreen()));
                          }),
                          _buildMenuListItem(context, Icons.group_add, '친구 관리 및 파티 초대', '준비 중', onTap: () {
                            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('친구 관리 기능은 준비 중입니다.')));
                          }),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildWalletItem(String title, String amount, {bool isHighlight = false}) {
    return Column(
      children: [
        Text(title, style: const TextStyle(color: Colors.white70, fontSize: 12)),
        const SizedBox(height: 8),
        Text(
          amount,
          style: TextStyle(
            color: isHighlight ? Colors.amberAccent : Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  Widget _buildMenuListItem(BuildContext context, IconData icon, String title, String? trailingText, {Color iconColor = Colors.white70, VoidCallback? onTap}) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(color: const Color(0xFF171721), borderRadius: BorderRadius.circular(12)),
        child: Icon(icon, color: iconColor, size: 20),
      ),
      title: Text(title, style: const TextStyle(color: Colors.white)),
      trailing: trailingText != null
          ? Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(trailingText, style: const TextStyle(color: Color(0xFFE5D5B5), fontSize: 14)),
                const SizedBox(width: 8),
                const Icon(Icons.chevron_right, color: Colors.white38),
              ],
            )
          : const Icon(Icons.chevron_right, color: Colors.white38),
      onTap: onTap,
    );
  }
}
