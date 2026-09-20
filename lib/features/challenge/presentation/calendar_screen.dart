import 'package:flutter/material.dart';

class CalendarScreen extends StatelessWidget {
  const CalendarScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? Colors.white : Colors.black87;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: Theme.of(context).appBarTheme.backgroundColor,
        iconTheme: Theme.of(context).appBarTheme.iconTheme,
        title: Text('나의 챌린지 캘린더', style: TextStyle(color: textColor, fontWeight: FontWeight.bold)),
        elevation: 0,
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '2026년 9월',
                  style: TextStyle(color: textColor, fontSize: 20, fontWeight: FontWeight.bold),
                ),
                Row(
                  children: [
                    Icon(Icons.chevron_left, color: textColor),
                    const SizedBox(width: 16),
                    Icon(Icons.chevron_right, color: textColor),
                  ],
                )
              ],
            ),
            const SizedBox(height: 24),
            // 요일 헤더
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: ['일', '월', '화', '수', '목', '금', '토']
                  .map((day) => Text(
                        day,
                        style: TextStyle(
                          color: day == '일' ? Colors.redAccent : (isDark ? Colors.white54 : Colors.black54),
                          fontWeight: FontWeight.bold,
                        ),
                      ))
                  .toList(),
            ),
            const SizedBox(height: 16),
            // 캘린더 그리드 (더미 UI)
            Expanded(
              child: GridView.builder(
                itemCount: 30, // 9월 30일까지 가정
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 7,
                  mainAxisSpacing: 16,
                  crossAxisSpacing: 8,
                  childAspectRatio: 0.7, // 세로로 약간 긴 형태
                ),
                itemBuilder: (context, index) {
                  final day = index + 1;
                  // 가짜 데이터: 3일, 5일, 12일, 19일에 챌린지가 있다고 가정
                  final hasChallenge = [3, 5, 12, 19].contains(day);
                  
                  return Column(
                    children: [
                      Text(
                        '\$day',
                        style: TextStyle(color: textColor, fontSize: 16),
                      ),
                      const SizedBox(height: 4),
                      if (hasChallenge)
                        Container(
                          width: 8,
                          height: 8,
                          decoration: const BoxDecoration(
                            color: Color(0xFFE5D5B5),
                            shape: BoxShape.circle,
                          ),
                        )
                    ],
                  );
                },
              ),
            ),
            // 하단 범례
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: isDark ? Colors.white12 : Colors.grey[200],
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  Container(
                    width: 12,
                    height: 12,
                    decoration: const BoxDecoration(color: Color(0xFFE5D5B5), shape: BoxShape.circle),
                  ),
                  const SizedBox(width: 8),
                  Text('인증해야 할 챌린지가 있는 날', style: TextStyle(color: textColor, fontSize: 14)),
                ],
              ),
            )
          ],
        ),
      ),
    );
  }
}
