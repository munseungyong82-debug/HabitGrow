import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:habit_party/features/profile/data/user_provider.dart';

class StoreScreen extends ConsumerWidget {
  const StoreScreen({super.key});

  void _purchaseItem(BuildContext context, WidgetRef ref, String itemName, int price) async {
    final user = ref.read(currentUserStreamProvider).value;
    if (user == null) return;

    if (user.points < price) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('포인트가 부족합니다!')));
      return;
    }

    // 포인트 차감 결제 처리 (Firestore 업데이트)
    await FirebaseFirestore.instance.collection('users').doc(user.id).update({
      'points': FieldValue.increment(-price)
    });

    if (context.mounted) {
      showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          backgroundColor: const Color(0xFF171721),
          title: const Text('구매 완료! 🎉', style: TextStyle(color: Colors.amber)),
          content: Text('$itemName을(를) 구매하셨습니다.\n남은 예치금: \${user.points - price} P', style: const TextStyle(color: Colors.white)),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('확인', style: TextStyle(color: Colors.white)),
            )
          ],
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserStreamProvider).value;

    return Scaffold(
      backgroundColor: const Color(0xFF0D0D1A),
      appBar: AppBar(
        backgroundColor: const Color(0xFF171721),
        title: const Text('스토어 🛒', style: TextStyle(color: Colors.white)),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: user == null ? const Center(child: CircularProgressIndicator()) : Column(
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: const BoxDecoration(
              color: Color(0xFF1E1E2C),
              border: Border(bottom: BorderSide(color: Colors.white12)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('내 예치금(포인트)', style: TextStyle(color: Colors.white70, fontSize: 16)),
                Text('\${user.points} P', style: const TextStyle(color: Colors.amberAccent, fontSize: 24, fontWeight: FontWeight.bold)),
              ],
            ),
          ),
          Expanded(
            child: GridView.count(
              padding: const EdgeInsets.all(16),
              crossAxisCount: 2,
              crossAxisSpacing: 16,
              mainAxisSpacing: 16,
              childAspectRatio: 0.75,
              children: [
                _buildStoreItem(context, ref, '🔥 불사조 부활권', '인증을 깜빡한 하루를 살려줍니다.', 3000, Icons.healing),
                _buildStoreItem(context, ref, '🐰 토끼 아바타', '프로필에 장착하는 귀여운 토끼', 5000, Icons.pets),
                _buildStoreItem(context, ref, '🐱 고양이 아바타', '프로필에 장착하는 도도한 고양이', 5000, Icons.pets),
                _buildStoreItem(context, ref, '👑 황금 왕관', '닉네임 옆에 황금 왕관 표시', 10000, Icons.workspace_premium),
              ],
            ),
          )
        ],
      ),
    );
  }

  Widget _buildStoreItem(BuildContext context, WidgetRef ref, String title, String desc, int price, IconData icon) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF171721),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white12),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 48, color: Colors.amber),
          const SizedBox(height: 16),
          Text(title, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: Text(desc, textAlign: TextAlign.center, style: const TextStyle(color: Colors.white54, fontSize: 12)),
          ),
          const Spacer(),
          Padding(
            padding: const EdgeInsets.all(12.0),
            child: SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => _purchaseItem(context, ref, title, price),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFE5D5B5),
                  foregroundColor: Colors.black,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                ),
                child: Text('\$price P 구매', style: const TextStyle(fontWeight: FontWeight.bold)),
              ),
            ),
          )
        ],
      ),
    );
  }
}
