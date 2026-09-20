import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:habit_party/core/models/challenge_model.dart';

// 탐색 마켓의 카테고리 필터 상태
final selectedCategoryProvider = NotifierProvider<CategoryNotifier, String>(CategoryNotifier.new);

class CategoryNotifier extends Notifier<String> {
  @override
  String build() => '🔥 인기';

  void setCategory(String newCategory) {
    state = newCategory;
  }
}

// 챌린지 전체 리스트 실시간 스트림
final challengesStreamProvider = StreamProvider<List<ChallengeModel>>((ref) {
  return FirebaseFirestore.instance
      .collection('challenges')
      .snapshots()
      .map((snapshot) {
    return snapshot.docs
        .map((doc) => ChallengeModel.fromJson(doc.data(), doc.id))
        .toList();
  });
});

// 카테고리에 따라 필터링된 리스트
final filteredChallengesProvider = Provider<List<ChallengeModel>>((ref) {
  final challengesAsyncValue = ref.watch(challengesStreamProvider);
  final selectedCategory = ref.watch(selectedCategoryProvider);

  return challengesAsyncValue.when(
    data: (challenges) {
      if (selectedCategory == '🔥 인기') {
        // 인기는 참가자 수 순으로 정렬해서 상위 항목 보여줌
        final sorted = List<ChallengeModel>.from(challenges)
          ..sort((a, b) => b.participantsCount.compareTo(a.participantsCount));
        return sorted;
      } else {
        // 선택된 카테고리만 필터링 (아이콘 제외하고 텍스트만 매칭)
        final categoryName = selectedCategory.split(' ').last;
        return challenges.where((c) => c.category == categoryName).toList();
      }
    },
    loading: () => [],
    error: (_, __) => [],
  );
});
