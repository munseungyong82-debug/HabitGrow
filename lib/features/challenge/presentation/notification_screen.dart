import 'package:flutter/material.dart';

class NotificationScreen extends StatelessWidget {
  const NotificationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? Colors.white : Colors.black87;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: Theme.of(context).appBarTheme.backgroundColor,
        iconTheme: Theme.of(context).appBarTheme.iconTheme,
        title: Text('알림', style: TextStyle(color: textColor, fontWeight: FontWeight.bold)),
        elevation: 0,
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(vertical: 8),
        children: [
          _buildNotificationItem(
            context,
            icon: Icons.group_add,
            iconColor: Colors.blueAccent,
            title: '챌린지 초대 도착',
            message: "'김플러터'님이 '매일 아침 조깅' 챌린지에 초대했습니다. 함께 즐겁게 습관을 만들어 볼까요?",
            timeAgo: '방금 전',
            hasAction: true,
            isDark: isDark,
          ),
          _buildNotificationItem(
            context,
            icon: Icons.emoji_events,
            iconColor: const Color(0xFFE5D5B5), // 골드
            title: '성장 포인트 적립 완료',
            message: "'물 2리터 마시기' 챌린지 인증에 성공했습니다! 성장 포인트 +100 P가 적립되었습니다.",
            timeAgo: '2시간 전',
            hasAction: false,
            isDark: isDark,
          ),
          _buildNotificationItem(
            context,
            icon: Icons.alarm,
            iconColor: Colors.redAccent,
            title: '인증 리마인더',
            message: "오늘 '아침 7시 기상' 챌린지 인증 마감까지 1시간 남았습니다! 서두르세요!",
            timeAgo: '어제',
            hasAction: false,
            isDark: isDark,
          ),
        ],
      ),
    );
  }

  Widget _buildNotificationItem(
    BuildContext context, {
    required IconData icon,
    required Color iconColor,
    required String title,
    required String message,
    required String timeAgo,
    required bool hasAction,
    required bool isDark,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: isDark ? Colors.white12 : Colors.black12)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            backgroundColor: iconColor.withOpacity(0.2),
            child: Icon(icon, color: iconColor),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(title, style: TextStyle(color: isDark ? Colors.white : Colors.black87, fontWeight: FontWeight.bold, fontSize: 16)),
                    Text(timeAgo, style: TextStyle(color: isDark ? Colors.white38 : Colors.black38, fontSize: 12)),
                  ],
                ),
                const SizedBox(height: 8),
                Text(message, style: TextStyle(color: isDark ? Colors.white70 : Colors.black54, height: 1.4)),
                if (hasAction) ...[
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      ElevatedButton(
                        onPressed: () {},
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFE5D5B5),
                          foregroundColor: Colors.black,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                          elevation: 0,
                        ),
                        child: const Text('수락하기', style: TextStyle(fontWeight: FontWeight.bold)),
                      ),
                      const SizedBox(width: 8),
                      OutlinedButton(
                        onPressed: () {},
                        style: OutlinedButton.styleFrom(
                          foregroundColor: isDark ? Colors.white70 : Colors.black54,
                          side: BorderSide(color: isDark ? Colors.white24 : Colors.black26),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                        ),
                        child: const Text('거절'),
                      ),
                    ],
                  )
                ]
              ],
            ),
          ),
        ],
      ),
    );
  }
}
