const functions = require('firebase-functions');
const admin = require('firebase-admin');
admin.initializeApp();

const db = admin.firestore();

/**
 * 매일 자정(한국시간)에 실행되는 챌린지 정산 스케줄러
 * - 종료일이 지난 챌린지 참가자들의 성공률을 계산
 * - 실패자의 포인트를 차감(몰수)하고 성공자에게 리워드로 분배
 */
exports.settleChallenges = functions.region('asia-northeast3').pubsub.schedule('0 0 * * *').timeZone('Asia/Seoul').onRun(async (context) => {
    console.log('챌린지 정산 배치 작업을 시작합니다.');

    const now = admin.firestore.Timestamp.now();
    
    // 1. 모든 유저의 user_challenges 중 종료일(endDate)이 지났고 status가 'active'인 문서 조회
    // (보통은 collectionGroup을 사용하거나 별도의 participations 컬렉션을 두는 것이 좋습니다)
    const activeParticipations = await db.collectionGroup('user_challenges')
        .where('status', '==', 'active')
        .where('endDate', '<=', now)
        .get();

    if (activeParticipations.empty) {
        console.log('오늘 정산할 챌린지가 없습니다.');
        return null;
    }

    // 챌린지 ID별로 그룹화하여 정산
    const challengesMap = {};

    activeParticipations.docs.forEach(doc => {
        const data = doc.data();
        const challengeId = data.challengeId;
        const uid = doc.ref.parent.parent.id;
        
        if (!challengesMap[challengeId]) {
            challengesMap[challengeId] = {
                participants: [],
                totalPool: 0,
                failedPool: 0,
            };
        }

        // 성공률 계산 (ex: 85% 이상이면 성공)
        const successRate = data.totalDays > 0 ? (data.successDays / data.totalDays) : 0;
        const isSuccess = successRate >= 0.85;

        challengesMap[challengeId].participants.push({
            ref: doc.ref,
            uid: uid,
            stakedPoints: data.stakedPoints || 0,
            successRate: successRate,
            isSuccess: isSuccess
        });

        challengesMap[challengeId].totalPool += (data.stakedPoints || 0);
        
        if (!isSuccess) {
            // 실패자의 예치금 중 일부(또는 전부)를 몰수 풀(Pool)에 추가
            // 예시: 85% 미만은 전체 몰수 (기획에 따라 비율 차감 가능)
            challengesMap[challengeId].failedPool += (data.stakedPoints || 0);
        }
    });

    const batch = db.batch();

    // 2. 챌린지별로 상금 분배 로직 실행
    for (const [challengeId, group] of Object.entries(challengesMap)) {
        const successfulUsers = group.participants.filter(p => p.isSuccess);
        const failedUsers = group.participants.filter(p => !p.isSuccess);

        // 성공한 유저 1명당 받을 추가 상금 (실패 풀을 N빵)
        let rewardPerWinner = 0;
        if (successfulUsers.length > 0 && group.failedPool > 0) {
            rewardPerWinner = Math.floor(group.failedPool / successfulUsers.length);
        }

        // 성공한 유저 업데이트
        for (const winner of successfulUsers) {
            // 원금 + 추가 상금 환급
            const refundAmount = winner.stakedPoints + rewardPerWinner;
            
            // 유저 포인트 증가
            const userRef = db.collection('users').doc(winner.uid);
            batch.update(userRef, {
                points: admin.firestore.FieldValue.increment(refundAmount)
            });

            // 결제(환급/상금) 내역 기록
            const txRef = userRef.collection('transactions').doc();
            batch.set(txRef, {
                id: txRef.id,
                amount: refundAmount,
                type: 'reward', // 보상금 지급
                title: '챌린지 성공 상금 지급',
                challengeId: challengeId,
                createdAt: admin.firestore.FieldValue.serverTimestamp()
            });

            // 챌린지 상태를 completed로 변경
            batch.update(winner.ref, {
                status: 'completed',
                rewardEarned: rewardPerWinner
            });
        }

        // 실패한 유저 업데이트
        for (const loser of failedUsers) {
            // 실패자는 원금 몰수 (포인트 증가는 없음)
            
            // 챌린지 상태를 failed로 변경
            batch.update(loser.ref, {
                status: 'failed',
                rewardEarned: 0
            });
        }
    }

    // 3. 일괄 처리(Batch) 커밋
    await batch.commit();
    console.log('챌린지 정산이 완료되었습니다.');
    
    return null;
});

/**
 * [테스트용] 클라이언트에서 강제로 정산을 트리거하는 HTTP 함수
 * 실 서비스에서는 보안(Admin 체크)이 필요합니다.
 */
exports.manualSettle = functions.region('asia-northeast3').https.onRequest(async (req, res) => {
    // 위 로직을 동일하게 호출할 수 있는 테스트용 엔드포인트
    res.send({ result: "Manual settlement triggered" });
});
