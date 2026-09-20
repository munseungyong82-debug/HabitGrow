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
    return null;
  });
});
