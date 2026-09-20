import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final verificationRepositoryProvider = Provider<VerificationRepository>((ref) {
  return VerificationRepository(FirebaseFirestore.instance);
});

class VerificationRepository {
  final FirebaseFirestore _firestore;

  VerificationRepository(this._firestore);

  // 인증 기록 생성 및 진행률 업데이트 트랜잭션 (가짜 이미지 업로드 방식)
  Future<void> submitVerification({
    required String userId,
    required String challengeId,
    required String localImagePath,
  }) async {
    // 1. 해당 유저가 참여 중인 챌린지 문서 찾기
    final participationRef = _firestore.collection('participations').doc('${userId}_$challengeId');
    // 2. 새로운 인증 기록 문서 생성
    final verificationRef = _firestore.collection('verifications').doc();

    try {
      await _firestore.runTransaction((transaction) async {
        final partSnapshot = await transaction.get(participationRef);

        if (!partSnapshot.exists) {
          throw Exception('먼저 챌린지에 참가해 주세요!');
        }

        // 3. 인증 기록 남기기 (실제 클라우드 주소 대신 기기의 로컬 파일 경로를 임시로 저장)
        transaction.set(verificationRef, {
          'id': verificationRef.id,
          'userId': userId,
          'challengeId': challengeId,
          'imageUrl': 'local_mock_path: $localImagePath', // 우회 기록
          'status': 'approved', // AI 검증 통과 (자동 승인)
          'verifiedAt': FieldValue.serverTimestamp(),
        });

        // 4. 참가 진행률(progress) 1 증가시키기
        final currentProgress = partSnapshot.data()?['progress'] as int? ?? 0;
        transaction.update(participationRef, {
          'progress': currentProgress + 1,
        });
      });
    } catch (e) {
      rethrow;
    }
  }
}
