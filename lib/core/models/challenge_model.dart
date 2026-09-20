class ChallengeModel {
  final String id;
  final String title;
  final String subtitle;
  final String category;
  final int deposit;
  final String duration;
  final int participantsCount;
  final bool isPartyMode;

  ChallengeModel({
    required this.id,
    required this.title,
    this.subtitle = '',
    this.category = '기타',
    required this.deposit,
    required this.duration,
    this.participantsCount = 0,
    required this.isPartyMode,
  });

  factory ChallengeModel.fromJson(Map<String, dynamic> json, String docId) {
    return ChallengeModel(
      id: docId,
      title: json['title'] ?? '',
      subtitle: json['subtitle'] ?? '',
      category: json['category'] ?? '기타',
      deposit: json['deposit'] ?? 0,
      duration: json['duration'] ?? '',
      participantsCount: json['participantsCount'] ?? 0,
      isPartyMode: json['isPartyMode'] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'title': title,
      'subtitle': subtitle,
      'category': category,
      'deposit': deposit,
      'duration': duration,
      'participantsCount': participantsCount,
      'isPartyMode': isPartyMode,
    };
  }
}
