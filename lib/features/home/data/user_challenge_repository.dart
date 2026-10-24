import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:habit_party/features/home/domain/user_challenge.dart';
import 'package:habit_party/main.dart';

final userChallengeRepositoryProvider = Provider<UserChallengeRepository>((ref) {
  return UserChallengeRepository(FirebaseFirestore.instance);
});

final todayHabitsProvider = StreamProvider<List<UserChallenge>>((ref) {
  final authUser = ref.watch(authStateProvider).value;
  if (authUser == null) {
    return Stream.value([]);
  }
  return ref.watch(userChallengeRepositoryProvider).watchTodayHabits(authUser.uid);
});

class UserChallengeRepository {
  final FirebaseFirestore _firestore;

  UserChallengeRepository(this._firestore);

  Stream<List<UserChallenge>> watchTodayHabits([String? uid]) {
    final targetUid = uid ?? FirebaseAuth.instance.currentUser?.uid;
    // 로그인하지 않은 상태면 빈 스트림 반환
    if (targetUid == null) {
      return Stream.value([]);
    }

    return _firestore
        .collection('users')
        .doc(targetUid)
        .collection('user_challenges')
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) => UserChallenge.fromFirestore(doc)).toList();
    });
  }

  Future<void> verifyChallenge(String challengeId) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) throw Exception('로그인이 필요합니다.');

    await _firestore
        .collection('users')
        .doc(user.uid)
        .collection('user_challenges')
        .doc(challengeId)
        .update({
      'isCompletedToday': true,
      'lastVerifiedAt': FieldValue.serverTimestamp(),
    });
  }
}
