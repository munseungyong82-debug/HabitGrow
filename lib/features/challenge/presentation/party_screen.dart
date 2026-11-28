import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:habit_party/features/challenge/presentation/challenge_detail_screen.dart';
import 'package:habit_party/features/challenge/data/challenge_repository.dart';
import 'package:habit_party/features/challenge/domain/challenge.dart';
import 'package:habit_party/features/profile/data/user_provider.dart';

IconData getIconFromCode(int codePoint) {
  switch (codePoint) {
    case 0xe6e8: return Icons.wb_sunny;
    case 0xe6a5: return Icons.water_drop;
    case 0xe3e0: return Icons.menu_book;
    case 0xe2bb: return Icons.fitness_center;
    case 0xe197: return Icons.create;
    default: return Icons.star;
  }
}

class PartyScreen extends ConsumerStatefulWidget {
  const PartyScreen({super.key});

  @override
  ConsumerState<PartyScreen> createState() => _PartyScreenState();
}

class _PartyScreenState extends ConsumerState<PartyScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final challengesAsync = ref.watch(challengesStreamProvider);
    final currentUser = ref.watch(currentUserStreamProvider).value;
    final isAdmin = currentUser?.isAdmin ?? false;

    return Scaffold(
      backgroundColor: const Color(0xFF0D0D1A),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0D0D1A),
        elevation: 0,
        title: const Text(
          '파티 탐색 🚀',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 24, color: Colors.white),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.search, color: Colors.white),
            onPressed: () {},
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: const Color(0xFFE5D5B5),
          labelColor: const Color(0xFFE5D5B5),
          unselectedLabelColor: Colors.white54,
          isScrollable: true,
          tabs: const [
            Tab(text: '전체'),
            Tab(text: '🔥 인기 파티'),
            Tab(text: '💪 건강/운동'),
            Tab(text: '📚 독서/학습'),
          ],
        ),
      ),
      body: challengesAsync.when(
        data: (challenges) {
          return TabBarView(
            controller: _tabController,
            children: [
              _buildPartyList(challenges), // 전체
              _buildPartyList(challenges.where((p) => p.isHot == true).toList()), // 인기
              _buildPartyList(challenges.where((p) => p.category == '건강').toList()), // 건강
              _buildPartyList(challenges.where((p) => p.category == '학습').toList()), // 독서
            ],
          );
        },
        loading: () => const Center(child: CircularProgressIndicator(color: Color(0xFFE5D5B5))),
        error: (err, stack) => Center(child: Text('데이터를 불러오지 못했습니다: \$err', style: const TextStyle(color: Colors.white))),
      ),
      floatingActionButton: isAdmin
          ? FloatingActionButton.extended(
              backgroundColor: const Color(0xFFE5D5B5),
              onPressed: () {},
              icon: const Icon(Icons.add, color: Colors.black),
              label: const Text('파티 만들기', style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
            )
          : null,
    );
  }

  Widget _buildPartyList(List<Challenge> parties) {
    if (parties.isEmpty) {
      return const Center(
        child: Text('등록된 파티가 없습니다.', style: TextStyle(color: Colors.white54)),
      );
    }
    
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: parties.length,
      itemBuilder: (context, index) {
        final party = parties[index];
        return _buildPartyCard(party);
      },
    );
  }

  Widget _buildPartyCard(Challenge party) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => ChallengeDetailScreen(
            challengeId: party.id,
            title: party.title,
            stakedPoints: party.stakedPoints,
          )),
        );
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        decoration: BoxDecoration(
          color: const Color(0xFF1E1E2C),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.white12),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.2),
              blurRadius: 10,
              offset: const Offset(0, 5),
            )
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 상단 이미지 & 뱃지 영역
            Container(
              height: 120,
              decoration: const BoxDecoration(
                color: Color(0xFF2A2A3D),
                borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
              ),
              child: Stack(
                children: [
                  Center(
                    child: Icon(getIconFromCode(party.iconCodePoint), size: 48, color: const Color(0xFFE5D5B5).withOpacity(0.5)),
                  ),
                  if (party.isHot == true)
                    Positioned(
                      top: 12,
                      left: 12,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.redAccent,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Text('🔥 HOT', style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold)),
                      ),
                    ),
                  Positioned(
                    bottom: 12,
                    right: 12,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.black54,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.group, size: 12, color: Colors.white),
                          const SizedBox(width: 4),
                          Text("\${party.participants}명 참여중", style: const TextStyle(color: Colors.white, fontSize: 11)),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            
            // 하단 정보 영역
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    party.category,
                    style: const TextStyle(color: Color(0xFFE5D5B5), fontSize: 12, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    party.title,
                    style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.calendar_today, size: 14, color: Colors.white54),
                          const SizedBox(width: 4),
                          Text(party.duration, style: const TextStyle(color: Colors.white54, fontSize: 12)),
                        ],
                      ),
                      Row(
                        children: [
                          const Icon(Icons.monetization_on, size: 14, color: Colors.amber),
                          const SizedBox(width: 4),
                          Text("\${party.stakedPoints}P 예치", style: const TextStyle(color: Colors.white70, fontSize: 12, fontWeight: FontWeight.bold)),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
