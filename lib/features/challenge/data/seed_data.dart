import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

Future<void> seedChallenges() async {
  final firestore = FirebaseFirestore.instance;
  final collection = firestore.collection('challenges');
  
  final snapshot = await collection.limit(1).get();
  if (snapshot.docs.isNotEmpty) return; // 이미 데이터가 있으면 스킵

  final dummyData = [
    {
      'id': 'seed_chal_1',
      'title': '매일 아침 6시 기상',
      'category': '미라클모닝',
      'participants': 124,
      'duration': '2주',
      'stakedPoints': 10000,
      'iconCodePoint': 0xe6e8, // Icons.wb_sunny
      'isHot': true,
      'createdAt': FieldValue.serverTimestamp(),
    },
    {
      'id': 'seed_chal_2',
      'title': '하루 물 2리터 마시기',
      'category': '건강',
      'participants': 89,
      'duration': '4주',
      'stakedPoints': 5000,
      'iconCodePoint': 0xe6a5, // Icons.water_drop
      'isHot': false,
      'createdAt': FieldValue.serverTimestamp(),
    },
    {
      'id': 'seed_chal_3',
      'title': '매일 책 10페이지 읽기',
      'category': '학습',
      'participants': 210,
      'duration': '1달',
      'stakedPoints': 20000,
      'iconCodePoint': 0xe3e0, // Icons.menu_book
      'isHot': true,
      'createdAt': FieldValue.serverTimestamp(),
    }
  ];

  for (var data in dummyData) {
    final id = data.remove('id') as String;
    await collection.doc(id).set(data);
  }

  // 로그인된 유저가 있다면 Home 탭에서 볼 수 있게 user_challenges에도 추가
  final user = FirebaseAuth.instance.currentUser;
  if (user != null) {
    final userChalRef = firestore.collection('users').doc(user.uid).collection('user_challenges');
    final userSnap = await userChalRef.limit(1).get();
    if (userSnap.docs.isEmpty) {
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
}
