import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:habit_party/features/challenge/domain/challenge.dart';

final challengeRepositoryProvider = Provider<ChallengeRepository>((ref) {
  return ChallengeRepository(FirebaseFirestore.instance);
});

// 실시간 챌린지 리스트 스트림 (마켓)
final challengesStreamProvider = StreamProvider<List<Challenge>>((ref) {
  return ref.read(challengeRepositoryProvider).watchChallenges();
});

class ChallengeRepository {
  final FirebaseFirestore _firestore;

  ChallengeRepository(this._firestore);

  Stream<List<Challenge>> watchChallenges() {
    return _firestore.collection('challenges').snapshots().map((snapshot) {
      return snapshot.docs.map((doc) => Challenge.fromFirestore(doc)).toList();
    });
  }

  Future<void> addChallenge(Challenge challenge) async {
    await _firestore.collection('challenges').add(challenge.toMap());
  }

  Future<void> joinChallenge({
    required String userId,
    required String challengeId,
    required int stakedPoints,
  }) async {
    // 챌린지 원본 데이터를 가져옵니다
    final chalDoc = await _firestore.collection('challenges').doc(challengeId).get();
    final data = chalDoc.data();
    if (data == null) throw Exception('챌린지를 찾을 수 없습니다.');

    // 챌린지 참여 로직 (user_challenges 서브컬렉션에 추가 등)
    await _firestore
        .collection('users')
        .doc(userId)
        .collection('user_challenges')
        .doc(challengeId)
        .set({
      'challengeId': challengeId,
      'title': data['title'],
      'category': data['category'],
      'iconCodePoint': data['iconCodePoint'],
      'stakedPoints': stakedPoints,
      'joinedAt': FieldValue.serverTimestamp(),
      'isCompletedToday': false,
    });
  }
}
