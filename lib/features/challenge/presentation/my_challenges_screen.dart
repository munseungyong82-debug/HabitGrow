import 'package:flutter/material.dart';

class MyChallengesScreen extends StatelessWidget {
  const MyChallengesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0D0D1A),
      appBar: AppBar(
        backgroundColor: const Color(0xFF171721),
        title: const Text('진행 중인 챌린지 🏃‍♂️', style: TextStyle(color: Colors.white)),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          _buildChallengeCard('아침 7시 미라클 모닝', '7일차 진행중 (50%)', 0.5),
          const SizedBox(height: 16),
          _buildChallengeCard('하루 2리터 물 마시기', '3일차 진행중 (10%)', 0.1),
        ],
      ),
    );
  }

  Widget _buildChallengeCard(String title, String status, double percent) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF171721),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Text(status, style: const TextStyle(color: Colors.amberAccent, fontSize: 14)),
          const SizedBox(height: 16),
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: LinearProgressIndicator(
              value: percent,
              minHeight: 10,
              backgroundColor: Colors.black26,
              color: const Color(0xFFE5D5B5),
            ),
          ),
        ],
      ),
    );
  }
}
