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

  // Firestore 사용자 데이터 및 기본 챌린지 안전 생성 (비동기 안전 처리)
  Future<void> _provisionUserSafely(User user) async {
    try {
      final docRef = _firestore.collection('users').doc(user.uid);
      final doc = await docRef.get().timeout(const Duration(seconds: 4));
      if (!doc.exists) {
        final email = user.email ?? '';
        final displayName = user.displayName;
        final defaultNickname = (displayName != null && displayName.trim().isNotEmpty)
            ? displayName.trim()
            : (email.isNotEmpty ? email.split('@')[0] : '챌린저');

        await docRef.set({
          'id': user.uid,
          'email': email,
          'nickname': defaultNickname,
          'exp': 0,
          'points': 5000, // 가입 축하 지원금 5,000P
          'createdAt': FieldValue.serverTimestamp(),
        }).timeout(const Duration(seconds: 4));

        // 신규 유저에게 기본 습관 챌린지 2개 자동 등록
        final userChalRef = docRef.collection('user_challenges');
        await userChalRef.doc('seed_chal_1').set({
          'challengeId': 'seed_chal_1',
          'title': '매일 아침 6시 기상',
          'category': '미라클모닝',
          'iconCodePoint': 0xe6e8,
          'stakedPoints': 10000,
          'isCompletedToday': false,
          'joinedAt': FieldValue.serverTimestamp(),
        }).timeout(const Duration(seconds: 3));

        await userChalRef.doc('seed_chal_2').set({
          'challengeId': 'seed_chal_2',
          'title': '하루 물 2리터 마시기',
          'category': '건강',
          'iconCodePoint': 0xe6a5,
          'stakedPoints': 5000,
          'isCompletedToday': true,
          'joinedAt': FieldValue.serverTimestamp(),
        }).timeout(const Duration(seconds: 3));
      }
    } catch (e) {
      // 네트워크 지연 또는 Firestore 오류 발생 시에도 로그인은 정상 진행되도록 예외 무시
      // ignore: avoid_print
      print('Firestore 프로비저닝 경고 (로그인 계속 진행됨): $e');
    }
  }

  // 이메일 회원가입
  Future<UserCredential> signUpWithEmail(String email, String password) async {
    final credential = await _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
    if (credential.user != null) {
      _provisionUserSafely(credential.user!);
    }
    return credential;
  }

  // 이메일 로그인
  Future<UserCredential> signInWithEmail(String email, String password) async {
    final credential = await _auth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
    if (credential.user != null) {
      _provisionUserSafely(credential.user!);
    }
    return credential;
  }

  // 구글 소셜 로그인
  Future<UserCredential?> signInWithGoogle() async {
    try {
      final GoogleSignIn googleSignIn = GoogleSignIn(
        serverClientId: '40341509771-caaj6lmvt00n7f66251hjqscldg2866r.apps.googleusercontent.com',
      );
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

      if (userCredential.user != null) {
        _provisionUserSafely(userCredential.user!);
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
        await _firestore.collection('users').doc(user.uid).delete();
        await user.delete();
      }
    } catch (e) {
      rethrow;
    }
  }
}
