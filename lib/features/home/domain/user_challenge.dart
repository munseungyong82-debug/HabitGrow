import 'package:cloud_firestore/cloud_firestore.dart';

class UserChallenge {
  final String id;
  final String challengeId;
  final String title;
  final String category;
  final int iconCodePoint;
  final int stakedPoints;
  final bool isCompletedToday;

  UserChallenge({
    required this.id,
    required this.challengeId,
    required this.title,
    required this.category,
    required this.iconCodePoint,
    required this.stakedPoints,
    required this.isCompletedToday,
  });

  factory UserChallenge.fromFirestore(DocumentSnapshot doc) {
    final data = (doc.data() as Map<String, dynamic>?) ?? {};
    return UserChallenge(
      id: doc.id,
      challengeId: data['challengeId']?.toString() ?? '',
      title: data['title']?.toString() ?? '알 수 없는 챌린지',
      category: data['category']?.toString() ?? '미분류',
      iconCodePoint: data['iconCodePoint'] is int
          ? data['iconCodePoint'] as int
          : int.tryParse(data['iconCodePoint']?.toString() ?? '') ?? 0xe6e8,
      stakedPoints: data['stakedPoints'] is int
          ? data['stakedPoints'] as int
          : int.tryParse(data['stakedPoints']?.toString() ?? '') ?? 0,
      isCompletedToday: data['isCompletedToday'] == true,
    );
  }
}
