import 'package:cloud_firestore/cloud_firestore.dart';

class Challenge {
  final String id;
  final String title;
  final String category;
  final int participants;
  final String duration;
  final int stakedPoints;
  final bool isHot;
  final int iconCodePoint;

  Challenge({
    required this.id,
    required this.title,
    required this.category,
    required this.participants,
    required this.duration,
    required this.stakedPoints,
    required this.isHot,
    required this.iconCodePoint,
  });

  factory Challenge.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return Challenge(
      id: doc.id,
      title: data['title'] ?? '',
      category: data['category'] ?? '',
      participants: data['participants'] ?? 0,
      duration: data['duration'] ?? '',
      stakedPoints: data['stakedPoints'] ?? 0,
      isHot: data['isHot'] ?? false,
      iconCodePoint: data['iconCodePoint'] ?? 0xe6e8, // Default icon
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'category': category,
      'participants': participants,
      'duration': duration,
      'stakedPoints': stakedPoints,
      'isHot': isHot,
      'iconCodePoint': iconCodePoint,
    };
  }
}
