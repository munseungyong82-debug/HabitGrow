import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:habitgrow/features/challenge/data/challenge_repository.dart';
import 'package:habitgrow/core/presentation/main_tab_provider.dart';

class ChallengeDetailScreen extends ConsumerStatefulWidget {
  final String challengeId;
  final String title;
  final int stakedPoints;
  
  const ChallengeDetailScreen({
    super.key, 
    required this.challengeId,
    required this.title,
    required this.stakedPoints,
  });

  @override
  ConsumerState<ChallengeDetailScreen> createState() => _ChallengeDetailScreenState();
}

class _ChallengeDetailScreenState extends ConsumerState<ChallengeDetailScreen> {
  bool _isLoading = false;

  Future<void> _joinChallenge() async {
    final user = FirebaseAuth.instance.currentUser;
    
    if (user == null) {
      showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          backgroundColor: const Color(0xFF171721),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: const Text('로그인 필요', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          content: const Text(
            '챌린지에 참가하려면 로그인이 필요합니다.\n로그인 화면으로 이동하시겠습니까?',
            style: TextStyle(color: Colors.white70),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('취소', style: TextStyle(color: Colors.white38)),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(ctx);
                ref.read(mainTabIndexProvider.notifier).setTab(0);
                Navigator.popUntil(context, (route) => route.isFirst);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFE5D5B5),
                foregroundColor: Colors.black,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              ),
              child: const Text('로그인하러 가기', style: TextStyle(fontWeight: FontWeight.bold)),
            ),
          ],
        ),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final repo = ref.read(challengeRepositoryProvider);
      
      await repo.joinChallenge(
        userId: user.uid,
        challengeId: widget.challengeId, 
        stakedPoints: 0,
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('🎉 챌린지 참여가 완료되었습니다! 매일 인증하고 성장 포인트를 모아보세요.')),
        );
        Navigator.pop(context); // 이전 화면으로 돌아가기
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString().replaceAll('Exception: ', ''))),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0D0D1A),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
        title: const Text('챌린지 상세', style: TextStyle(color: Colors.white)),
      ),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // 챌린지 대표 이미지
            Container(
              height: 200,
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xFF2C2C54), Color(0xFF474787)],
                ),
              ),
              child: const Center(
                child: Icon(Icons.local_fire_department, size: 80, color: Colors.amber),
              ),
            ),
            
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: const Color(0xFFE5D5B5),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Text('진행예정', style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 12)),
                        ),
                        const SizedBox(width: 8),
                        const Text('🔥 참여자 1,240명', style: TextStyle(color: Colors.grey, fontSize: 14)),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Text(
                      widget.title,
                      style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white),
                    ),
                    const SizedBox(height: 24),
                    
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: const Color(0xFF171721),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: Colors.white12),
                      ),
                      child: Column(
                        children: [
                          _buildInfoRow(Icons.calendar_today, '진행 기간', '9월 25일 ~ 10월 8일 (2주)'),
                          const Divider(color: Colors.white12, height: 24),
                          _buildInfoRow(Icons.check_circle_outline, '인증 빈도', '매일 (주 7일)'),
                          const Divider(color: Colors.white12, height: 24),
                          _buildInfoRow(Icons.timer_outlined, '인증 시간', '오전 06:00 ~ 오전 07:30'),
                          const Divider(color: Colors.white12, height: 24),
                          _buildInfoRow(Icons.eco, '참여 혜택', '무료 참여 · 매일 +100 P'),
                        ],
                      ),
                    ),
                    const SizedBox(height: 32),
                    
                    const Text('인증 방법 (AI 자동 검증)', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 12),
                    const Text(
                      '현재 시간을 확인할 수 있는 시계나 타이머가 보이도록 사진을 촬영해 주세요. AI가 사진을 분석하여 즉시 인증을 확인하고 성장 포인트를 적립해 드립니다.',
                      style: TextStyle(color: Colors.white70, height: 1.5),
                    ),
                  ],
                ),
              ),
            ),
            
            // 하단 참가 버튼 영역
            Container(
              padding: const EdgeInsets.all(24.0),
              decoration: const BoxDecoration(
                color: Color(0xFF171721),
                border: Border(top: BorderSide(color: Colors.white12)),
              ),
              child: SizedBox(
                height: 56,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _joinChallenge,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFE5D5B5),
                    foregroundColor: Colors.black,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  child: _isLoading
                      ? const CircularProgressIndicator(color: Colors.black)
                      : const Text('무료로 챌린지 참가하기', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(icon, color: Colors.grey, size: 20),
        const SizedBox(width: 8),
        Text(label, style: const TextStyle(color: Colors.grey)),
        const Spacer(),
        Text(value, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
      ],
    );
  }
}
