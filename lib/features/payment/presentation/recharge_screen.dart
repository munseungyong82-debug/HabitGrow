import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:habit_party/features/payment/presentation/payment_screen.dart';

class RechargeScreen extends ConsumerStatefulWidget {
  const RechargeScreen({super.key});

  @override
  ConsumerState<RechargeScreen> createState() => _RechargeScreenState();
}

class _RechargeScreenState extends ConsumerState<RechargeScreen> {
  int _selectedAmount = 10000; // 기본 선택 금액 1만원
  final _currencyFormat = NumberFormat('#,###');

  final List<int> _chargeOptions = [
    5000,
    10000,
    30000,
    50000,
    100000,
  ];

  Future<void> _processPayment() async {
    // 2단계: 결제 PG 연동 (PaymentScreen 호출)
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => PaymentScreen(amount: _selectedAmount),
      ),
    );

    // 결제창에서 돌아왔을 때 결과 처리
    if (result != null && result is Map<String, String>) {
      final isSuccess = result['imp_success'] == 'true';
      if (isSuccess) {
        // 결제 성공 -> 파이어베이스 업데이트 로직
        try {
          final user = FirebaseAuth.instance.currentUser;
          if (user != null) {
            final batch = FirebaseFirestore.instance.batch();
            final userRef = FirebaseFirestore.instance.collection('users').doc(user.uid);
            
            // 1. 포인트 증가
            batch.update(userRef, {'points': FieldValue.increment(_selectedAmount)});
            
            // 2. 결제 내역 기록
            final txRef = userRef.collection('transactions').doc();
            batch.set(txRef, {
              'id': txRef.id,
              'amount': _selectedAmount,
              'type': 'charge', // charge, refund, stake, reward
              'title': '포인트 충전',
              'createdAt': FieldValue.serverTimestamp(),
            });

            await batch.commit();
          }

          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('결제 성공! ${_currencyFormat.format(_selectedAmount)}P가 충전되었습니다.')),
            );
            Navigator.pop(context); // 충전 화면 닫고 마이페이지로 복귀
          }
        } catch (e) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('포인트 업데이트 실패: $e')),
            );
          }
        }
      } else {
        // 결제 실패 또는 취소
        final errorMsg = result['error_msg'] ?? '결제가 취소되었습니다.';
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(errorMsg)),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0D0D1A),
      appBar: AppBar(
        backgroundColor: const Color(0xFF171721),
        title: const Text('포인트 충전', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                '충전하실 금액을\n선택해 주세요.',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                  height: 1.3,
                ),
              ),
              const SizedBox(height: 32),
              
              // 충전 금액 선택 그리드
              Expanded(
                child: GridView.builder(
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    childAspectRatio: 2.5,
                    crossAxisSpacing: 16,
                    mainAxisSpacing: 16,
                  ),
                  itemCount: _chargeOptions.length,
                  itemBuilder: (context, index) {
                    final amount = _chargeOptions[index];
                    final isSelected = _selectedAmount == amount;
                    
                    return GestureDetector(
                      onTap: () {
                        setState(() {
                          _selectedAmount = amount;
                        });
                      },
                      child: Container(
                        decoration: BoxDecoration(
                          color: isSelected ? const Color(0xFFE5D5B5).withOpacity(0.15) : const Color(0xFF1E1E2C),
                          border: Border.all(
                            color: isSelected ? const Color(0xFFE5D5B5) : Colors.white12,
                            width: 2,
                          ),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Center(
                          child: Text(
                            '₩ \${_currencyFormat.format(amount)}',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: isSelected ? const Color(0xFFE5D5B5) : Colors.white70,
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
              
              // 결제 안내 텍스트
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFF1E1E2C),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.info_outline, color: Colors.white54, size: 20),
                    SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        '포인트는 챌린지 참여 시 예치금으로 사용되며, 결제 취소 및 환불 규정은 이용약관을 따릅니다.',
                        style: TextStyle(color: Colors.white54, fontSize: 13, height: 1.4),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // 하단 결제 버튼
              ElevatedButton(
                onPressed: _processPayment,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 18),
                  backgroundColor: const Color(0xFFE5D5B5),
                  foregroundColor: Colors.black,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  elevation: 0,
                ),
                child: Text(
                  '\${_currencyFormat.format(_selectedAmount)}원 충전하기',
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
