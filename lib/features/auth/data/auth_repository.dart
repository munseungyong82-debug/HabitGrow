import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_sign_in/google_sign_in.dart';

// 파이어베이스 Auth 인스턴스를 제공하는 Provider
final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepository(FirebaseAuth.instance, FirebaseFirestore.instance);
});

class AuthRepository {
  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;

  AuthRepository(this._auth, this._firestore);

  // 이메일 회원가입 및 Firestore 초기 데이터 생성
  Future<UserCredential> signUpWithEmail(String email, String password) async {
    try {
      final credential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      
      // 회원가입 성공 시 Firestore 'users' 컬렉션에 해당 유저 문서 생성
      if (credential.user != null) {
        final defaultNickname = email.split('@')[0]; // 이메일 앞부분을 닉네임으로 사용
        await _firestore.collection('users').doc(credential.user!.uid).set({
          'id': credential.user!.uid,
          'email': email,
          'nickname': defaultNickname,
          'exp': 0,
          'points': 5000, // 가입 축하 지원금 5,000P
          'createdAt': FieldValue.serverTimestamp(),
        });

        // 신규 유저에게 기본 습관 챌린지 2개 자동 등록
        final userChalRef = _firestore.collection('users').doc(credential.user!.uid).collection('user_challenges');
        await userChalRef.doc('seed_chal_1').set({
          'challengeId': 'seed_chal_1',
          'title': '매일 아침 6시 기상',
          'category': '미라클모닝',
          'iconCodePoint': 0xe6e8,
          'stakedPoints': 10000,
          'isCompletedToday': false,
          'joinedAt': FieldValue.serverTimestamp(),
        });
        await userChalRef.doc('seed_chal_2').set({
          'challengeId': 'seed_chal_2',
          'title': '하루 물 2리터 마시기',
          'category': '건강',
          'iconCodePoint': 0xe6a5,
          'stakedPoints': 5000,
          'isCompletedToday': true,
          'joinedAt': FieldValue.serverTimestamp(),
        });
      }
      
      return credential;
    } catch (e) {
      rethrow;
    }
  }

  // 이메일 로그인 및 누락된 DB 정보 자동 복구
  Future<UserCredential> signInWithEmail(String email, String password) async {
    try {
      final credential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      
      // 구형 계정(DB 연동 전 가입자) 복구 로직: Firestore에 문서가 없으면 생성해줌
      if (credential.user != null) {
        final doc = await _firestore.collection('users').doc(credential.user!.uid).get();
        if (!doc.exists) {
          final defaultNickname = email.split('@')[0];
          await _firestore.collection('users').doc(credential.user!.uid).set({
            'id': credential.user!.uid,
            'email': email,
            'nickname': defaultNickname,
            'exp': 0,
            'points': 5000,
            'createdAt': FieldValue.serverTimestamp(),
          });
        }
      }
      
      return credential;
    } catch (e) {
      rethrow;
    }
  }

  // 구글 소셜 로그인
  Future<UserCredential?> signInWithGoogle() async {
    try {
      final GoogleSignIn googleSignIn = GoogleSignIn();
      final GoogleSignInAccount? googleUser = await googleSignIn.signIn();
      
      // 사용자가 구글 로그인 창을 닫았거나 취소한 경우
      if (googleUser == null) {
        return null;
      }

      final GoogleSignInAuthentication googleAuth = await googleUser.authentication;
      final AuthCredential credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      final userCredential = await _auth.signInWithCredential(credential);

      // Firestore 유저 문서 확인 및 자동 생성
      if (userCredential.user != null) {
        final uid = userCredential.user!.uid;
        final doc = await _firestore.collection('users').doc(uid).get();
        if (!doc.exists) {
          final email = userCredential.user!.email ?? '';
          final displayName = userCredential.user!.displayName;
          final defaultNickname = (displayName != null && displayName.trim().isNotEmpty)
              ? displayName.trim()
              : (email.isNotEmpty ? email.split('@')[0] : '챌린저');

          await _firestore.collection('users').doc(uid).set({
            'id': uid,
            'email': email,
            'nickname': defaultNickname,
            'exp': 0,
            'points': 5000,
            'createdAt': FieldValue.serverTimestamp(),
          });

          // 신규 유저에게 기본 습관 챌린지 2개 자동 등록
          final userChalRef = _firestore.collection('users').doc(uid).collection('user_challenges');
          await userChalRef.doc('seed_chal_1').set({
            'challengeId': 'seed_chal_1',
            'title': '매일 아침 6시 기상',
            'category': '미라클모닝',
            'iconCodePoint': 0xe6e8,
            'stakedPoints': 10000,
            'isCompletedToday': false,
            'joinedAt': FieldValue.serverTimestamp(),
          });
          await userChalRef.doc('seed_chal_2').set({
            'challengeId': 'seed_chal_2',
            'title': '하루 물 2리터 마시기',
            'category': '건강',
            'iconCodePoint': 0xe6a5,
            'stakedPoints': 5000,
            'isCompletedToday': true,
            'joinedAt': FieldValue.serverTimestamp(),
          });
        }
      }

      return userCredential;
    } catch (e) {
      rethrow;
    }
  }

  // 로그아웃
  Future<void> signOut() async {
    try {
      await GoogleSignIn().signOut();
    } catch (_) {}
    await _auth.signOut();
  }

  // 회원 탈퇴 (DB 데이터 및 Auth 계정 영구 삭제)
  Future<void> deleteAccount() async {
    try {
      final user = _auth.currentUser;
      if (user != null) {
        // 1. DB(Firestore)에서 유저 문서 삭제
        await _firestore.collection('users').doc(user.uid).delete();
        // 2. Auth에서 계정 영구 삭제
        await user.delete();
      }
    } catch (e) {
      rethrow;
    }
  }
}
