import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class ProSubscriptionScreen extends ConsumerStatefulWidget {
  const ProSubscriptionScreen({super.key});

  @override
  ConsumerState<ProSubscriptionScreen> createState() => _ProSubscriptionScreenState();
}

class _ProSubscriptionScreenState extends ConsumerState<ProSubscriptionScreen> {
  bool _isYearlySelected = true; // 기본으로 연간 구독 선택
  bool _isLoading = false;

  Future<void> _processAppleIAP() async {
    setState(() => _isLoading = true);
    
    // TODO: 실제 in_app_purchase 패키지 연동 로직
    // 테스트 환경을 위한 가상 구독 딜레이
    await Future.delayed(const Duration(seconds: 2));
    
    if (mounted) {
      setState(() => _isLoading = false);
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          backgroundColor: const Color(0xFF1E1E2C),
          title: const Row(
            children: [
              Icon(Icons.check_circle, color: Color(0xFFE5D5B5)),
              SizedBox(width: 8),
              Text('구독 완료', style: TextStyle(color: Colors.white)),
            ],
          ),
          content: const Text(
            'Habit Party PRO 구독이 완료되었습니다!\n이제 모든 프리미엄 기능을 사용할 수 있습니다.\n\n(실제 앱스토어 심사 후 Apple IAP로 대체됩니다.)',
            style: TextStyle(color: Colors.white70),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context); // 팝업 닫기
                Navigator.pop(context); // 구독 화면 닫기 (마이페이지로 이동)
              },
              child: const Text('확인', style: TextStyle(color: Color(0xFFE5D5B5))),
            ),
          ],
        ),
      );
    }
  }

  Widget _buildBenefitItem(IconData icon, String title, String description) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 24.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFFE5D5B5).withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: const Color(0xFFE5D5B5), size: 28),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 4),
                Text(description, style: const TextStyle(color: Colors.white54, fontSize: 14, height: 1.4)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPlanCard({
    required bool isSelected,
    required String title,
    required String price,
    required String description,
    String? badgeText,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFFE5D5B5).withOpacity(0.1) : const Color(0xFF1E1E2C),
          border: Border.all(
            color: isSelected ? const Color(0xFFE5D5B5) : Colors.white12,
            width: isSelected ? 2 : 1,
          ),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Row(
              children: [
                Icon(
                  isSelected ? Icons.radio_button_checked : Icons.radio_button_unchecked,
                  color: isSelected ? const Color(0xFFE5D5B5) : Colors.white54,
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title, style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 4),
                      Text(description, style: const TextStyle(color: Colors.white54, fontSize: 12)),
                    ],
                  ),
                ),
                Text(price, style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
              ],
            ),
            if (badgeText != null)
              Positioned(
                top: -30,
                right: 0,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.redAccent,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    badgeText,
                    style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0D0D1A),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 16),
                // 헤더 영역
                Center(
                  child: Column(
                    children: [
                      const Icon(Icons.workspace_premium, color: Color(0xFFE5D5B5), size: 64),
                      const SizedBox(height: 16),
                      const Text(
                        'Habit Party PRO',
                        style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Colors.white),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '최고의 습관 형성 경험을 누려보세요',
                        style: TextStyle(fontSize: 16, color: Colors.white.withOpacity(0.7)),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 48),

                // 혜택 리스트
                _buildBenefitItem(
                  Icons.block,
                  '광고 완벽 제거',
                  '앱 내 모든 광고가 사라지며, 더욱 쾌적하게 챌린지에 집중할 수 있습니다.',
                ),
                _buildBenefitItem(
                  Icons.all_inclusive,
                  '무제한 챌린지 참여',
                  '동시 참여 가능한 챌린지 개수 제한이 해제됩니다.',
                ),
                _buildBenefitItem(
                  Icons.auto_awesome,
                  'AI 맞춤형 습관 분석',
                  '내 습관 데이터를 바탕으로 주간 AI 리포트와 피드백을 제공합니다.',
                ),
                _buildBenefitItem(
                  Icons.star,
                  'PRO 전용 프로필 뱃지',
                  '내 프로필과 챌린지 랭킹에 골드 PRO 뱃지가 표시됩니다.',
                ),
                const SizedBox(height: 32),

                // 요금제 선택
                const Text(
                  '요금제 선택',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
                ),
                const SizedBox(height: 16),
                
                _buildPlanCard(
                  isSelected: _isYearlySelected,
                  title: '연간 구독 (추천)',
                  description: '월 ₩4,083 상당',
                  price: '₩49,000 / 년',
                  badgeText: '30% 할인',
                  onTap: () => setState(() => _isYearlySelected = true),
                ),
                const SizedBox(height: 16),
                _buildPlanCard(
                  isSelected: !_isYearlySelected,
                  title: '월간 구독',
                  description: '언제든 취소 가능',
                  price: '₩5,900 / 월',
                  onTap: () => setState(() => _isYearlySelected = false),
                ),
                const SizedBox(height: 48),

                // 하단 결제 버튼
                ElevatedButton(
                  onPressed: _isLoading ? null : _processAppleIAP,
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 18),
                    backgroundColor: const Color(0xFFE5D5B5),
                    foregroundColor: Colors.black,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: _isLoading
                      ? const SizedBox(
                          height: 24,
                          width: 24,
                          child: CircularProgressIndicator(color: Colors.black, strokeWidth: 3),
                        )
                      : Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: const [
                            Icon(Icons.apple, size: 24),
                            SizedBox(width: 8),
                            Text(
                              'Apple로 구독하기',
                              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                            ),
                          ],
                        ),
                ),
                const SizedBox(height: 16),
                const Center(
                  child: Text(
                    '결제 시 앱스토어 계정으로 청구되며, 구독은 언제든지 취소할 수 있습니다.',
                    style: TextStyle(color: Colors.white38, fontSize: 12),
                    textAlign: TextAlign.center,
                  ),
                ),
                const SizedBox(height: 48),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
