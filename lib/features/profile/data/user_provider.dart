import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:habit_party/core/models/user_model.dart';
import 'package:habit_party/main.dart'; // authStateProvider를 가져오기 위함

// 현재 로그인한 유저의 정보를 실시간으로 구독(Stream)하는 Provider
final currentUserStreamProvider = StreamProvider<UserModel?>((ref) {
  // 인증 상태를 실시간으로 감시해야 계정이 바뀌거나 정보가 갱신될 때 즉시 반응합니다!
  final authUser = ref.watch(authStateProvider).value;
  
  if (authUser == null) {
    return Stream.value(null);
  }

  // Firestore의 'users' 컬렉션에서 내 문서를 실시간으로 감시
  return FirebaseFirestore.instance
      .collection('users')
      .doc(authUser.uid)
      .snapshots()
      .map((snapshot) {
    if (snapshot.exists && snapshot.data() != null) {
      return UserModel.fromJson(snapshot.data()!);
    }
    
    // 문서가 아직 생성되지 않은 경우 자동 복구 생성
    final defaultNickname = authUser.email?.split('@')[0] ?? '챌린저';
    FirebaseFirestore.instance.collection('users').doc(authUser.uid).set({
      'id': authUser.uid,
      'email': authUser.email ?? '',
      'nickname': defaultNickname,
      'exp': 0,
      'points': 5000,
      'createdAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));

    return UserModel(
      id: authUser.uid,
      email: authUser.email ?? '',
      nickname: defaultNickname,
      exp: 0,
      points: 5000,
    );
  });
});
