import 'package:flutter/material.dart';

class MyCalendarScreen extends StatelessWidget {
  const MyCalendarScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // 임시 달력 데이터 (30일치)
    final List<String> statuses = List.generate(30, (index) {
      if (index < 10) return 'success';
      if (index == 10) return 'fail';
      if (index < 15) return 'success';
      return 'upcoming';
    });

    return Scaffold(
      backgroundColor: const Color(0xFF0D0D1A),
      appBar: AppBar(
        backgroundColor: const Color(0xFF171721),
        title: const Text('나의 인증 캘린더 📅', style: TextStyle(color: Colors.white)),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          children: [
            const Text('2026년 9월', style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold)),
            const SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: const [
                Text('✅ 14일 성공', style: TextStyle(color: Colors.greenAccent, fontSize: 16)),
                Text('❌ 1일 실패', style: TextStyle(color: Colors.redAccent, fontSize: 16)),
              ],
            ),
            const SizedBox(height: 24),
            Expanded(
              child: GridView.builder(
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 7,
                  crossAxisSpacing: 8,
                  mainAxisSpacing: 8,
                ),
                itemCount: 30,
                itemBuilder: (context, index) {
                  final status = statuses[index];
                  Color bgColor;
                  String emoji;

                  if (status == 'success') {
                    bgColor = Colors.green.withOpacity(0.2);
                    emoji = '✅';
                  } else if (status == 'fail') {
                    bgColor = Colors.red.withOpacity(0.2);
                    emoji = '❌';
                  } else {
                    bgColor = Colors.white10;
                    emoji = '⚪';
                  }

                  return Container(
                    decoration: BoxDecoration(
                      color: bgColor,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text('\${index + 1}', style: const TextStyle(color: Colors.white70, fontSize: 12)),
                          const SizedBox(height: 4),
                          Text(emoji, style: const TextStyle(fontSize: 16)),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
