import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:intl/intl.dart';

class PointHistoryScreen extends ConsumerStatefulWidget {
  const PointHistoryScreen({super.key});

  @override
  ConsumerState<PointHistoryScreen> createState() => _PointHistoryScreenState();
}

class _PointHistoryScreenState extends ConsumerState<PointHistoryScreen> {
  final _currencyFormat = NumberFormat('#,###');

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return const Scaffold(body: Center(child: Text('로그인이 필요합니다.')));

    return Scaffold(
      backgroundColor: const Color(0xFF0D0D1A),
      appBar: AppBar(
        backgroundColor: const Color(0xFF171721),
        title: const Text('성장 포인트 내역', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('users')
            .doc(user.uid)
            .collection('transactions')
            .orderBy('createdAt', descending: true)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator(color: Color(0xFFE5D5B5)));
          }

          if (snapshot.hasError) {
            return const Center(child: Text('내역을 불러오는데 실패했습니다.', style: TextStyle(color: Colors.white)));
          }

          final docs = snapshot.data?.docs ?? [];

          if (docs.isEmpty) {
            return const Center(
              child: Text('아직 포인트 적립/사용 내역이 없습니다.', style: TextStyle(color: Colors.white54)),
            );
          }

          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: docs.length,
            separatorBuilder: (context, index) => const Divider(color: Colors.white12),
            itemBuilder: (context, index) {
              final data = docs[index].data() as Map<String, dynamic>;
              final title = data['title'] ?? '알 수 없음';
              final amount = data['amount'] ?? 0;
              final type = data['type'] ?? 'unknown';
              
              Timestamp? createdAt = data['createdAt'];
              String dateStr = '';
              if (createdAt != null) {
                dateStr = DateFormat('yyyy.MM.dd HH:mm').format(createdAt.toDate());
              }

              // type: charge(+), refund(-), stake(-), reward(+)
              bool isPositive = type == 'charge' || type == 'reward';
              String amountStr = '${isPositive ? '+' : '-'}${_currencyFormat.format(amount)} P';
              Color amountColor = isPositive ? const Color(0xFFE5D5B5) : Colors.white70;

              return ListTile(
                title: Text(title, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                subtitle: Text(dateStr, style: const TextStyle(color: Colors.white38, fontSize: 12)),
                trailing: Text(
                  amountStr,
                  style: TextStyle(color: amountColor, fontWeight: FontWeight.bold, fontSize: 16),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
