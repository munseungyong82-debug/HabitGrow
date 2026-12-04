import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:habitgrow/features/home/domain/user_challenge.dart';
import 'package:habitgrow/main.dart';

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

    final userRef = _firestore.collection('users').doc(user.uid);
    final challengeRef = userRef.collection('user_challenges').doc(challengeId);

    await challengeRef.update({
      'isCompletedToday': true,
      'lastVerifiedAt': FieldValue.serverTimestamp(),
    });

    // 습관 인증 성공 시 성장 포인트(+100 P) 및 경험치(+25 EXP) 보상 적립
    await userRef.set({
      'points': FieldValue.increment(100),
      'exp': FieldValue.increment(25),
    }, SetOptions(merge: true));

    await userRef.collection('transactions').add({
      'title': '습관 인증 성장 포인트 보상',
      'amount': 100,
      'type': 'reward',
      'createdAt': FieldValue.serverTimestamp(),
    });
  }
}
