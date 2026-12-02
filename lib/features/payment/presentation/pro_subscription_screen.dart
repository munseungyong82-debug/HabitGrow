import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:habitgrow/core/constants/terms_constants.dart';
import 'package:habitgrow/core/presentation/terms_screen.dart';
import 'package:habitgrow/core/services/payment_service.dart';
import 'package:purchases_flutter/purchases_flutter.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class ProSubscriptionScreen extends ConsumerStatefulWidget {
  const ProSubscriptionScreen({super.key});

  @override
  ConsumerState<ProSubscriptionScreen> createState() => _ProSubscriptionScreenState();
}

class _ProSubscriptionScreenState extends ConsumerState<ProSubscriptionScreen> {
  bool _isLoading = true;
  bool _isProcessing = false;
  
  Package? _monthlyPackage;
  Package? _yearlyPackage;
  Package? _selectedPackage;

  @override
  void initState() {
    super.initState();
    _fetchOfferings();
  }

  Future<void> _fetchOfferings() async {
    final paymentService = ref.read(paymentServiceProvider);
    
    // Login to RevenueCat with Firebase UID
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      await paymentService.login(user.uid);
    }

    final offerings = await paymentService.getOfferings();
    if (offerings != null && offerings.current != null) {
      setState(() {
        _monthlyPackage = offerings.current!.monthly;
        _yearlyPackage = offerings.current!.annual;
        _selectedPackage = _yearlyPackage ?? _monthlyPackage;
        _isLoading = false;
      });
    } else {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _processPurchase() async {
    if (_selectedPackage == null) return;

    setState(() {
      _isProcessing = true;
    });

    final paymentService = ref.read(paymentServiceProvider);
    final success = await paymentService.purchasePackage(_selectedPackage!);

    if (mounted) {
      setState(() {
        _isProcessing = false;
      });
      if (success) {
        // Update user document in Firestore to show PRO status
        final user = FirebaseAuth.instance.currentUser;
        if (user != null) {
          await FirebaseFirestore.instance.collection('users').doc(user.uid).update({
            'isPro': true,
          });
        }

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('HabitGrow PRO 구독이 완료되었습니다! 🎉')),
        );
        Navigator.pop(context);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('결제를 취소했거나 오류가 발생했습니다.')),
        );
      }
    }
  }

  Future<void> _restorePurchases() async {
    setState(() {
      _isProcessing = true;
    });

    final paymentService = ref.read(paymentServiceProvider);
    final restored = await paymentService.restorePurchases();

    if (mounted) {
      setState(() {
        _isProcessing = false;
      });
      if (restored) {
        final user = FirebaseAuth.instance.currentUser;
        if (user != null) {
          await FirebaseFirestore.instance.collection('users').doc(user.uid).update({
            'isPro': true,
          });
        }
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('HabitGrow PRO 구독이 복원되었습니다! 🎉')),
        );
        Navigator.pop(context);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('복원할 활성 구독 내역이 없습니다.')),
        );
      }
    }
  }

  void _openTerms(BuildContext context) {
    final locale = Localizations.localeOf(context).languageCode;
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => TermsScreen(
          title: '서비스 이용약관',
          content: getTermsOfServiceText(locale),
        ),
      ),
    );
  }

  void _openPrivacyPolicy(BuildContext context) {
    final locale = Localizations.localeOf(context).languageCode;
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => TermsScreen(
          title: '개인정보 처리방침',
          content: getPrivacyPolicyText(locale),
        ),
      ),
    );
  }

  Widget _buildBenefitItem(IconData icon, String title, String description) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 24.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFFE5D5B5).withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: const Color(0xFFE5D5B5), size: 24),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
                const SizedBox(height: 4),
                Text(description, style: const TextStyle(color: Colors.white54, fontSize: 14, height: 1.4)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPlanCard({
    required bool isSelected,
    required Package package,
    String? badgeText,
    required VoidCallback onTap,
  }) {
    final product = package.storeProduct;
    final title = package.packageType == PackageType.annual ? '연간 구독 (추천)' : '월간 구독';
    final price = product.priceString;
    
    // Calculate monthly equivalent for annual
    String description = '';
    if (package.packageType == PackageType.annual) {
      final monthlyEquivalent = product.price / 12;
      description = '월 ₩${monthlyEquivalent.toStringAsFixed(0)} 상당';
    } else {
      description = '언제든 취소 가능';
    }

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFFE5D5B5).withOpacity(0.1) : const Color(0xFF1E1E2C),
          border: Border.all(
            color: isSelected ? const Color(0xFFE5D5B5) : Colors.white12,
            width: isSelected ? 2 : 1,
          ),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Row(
              children: [
                Icon(
                  isSelected ? Icons.radio_button_checked : Icons.radio_button_unchecked,
                  color: isSelected ? const Color(0xFFE5D5B5) : Colors.white54,
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title, style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 4),
                      Text(description, style: const TextStyle(color: Colors.white54, fontSize: 12)),
                    ],
                  ),
                ),
                Text(price, style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
              ],
            ),
            if (badgeText != null)
              Positioned(
                top: -30,
                right: 0,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.redAccent,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    badgeText,
                    style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0D0D1A),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: SafeArea(
        child: _isLoading 
        ? const Center(child: CircularProgressIndicator(color: Color(0xFFE5D5B5)))
        : SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 16),
                Center(
                  child: Column(
                    children: [
                      const Icon(Icons.workspace_premium, color: Color(0xFFE5D5B5), size: 64),
                      const SizedBox(height: 16),
                      const Text(
                        'HabitGrow PRO',
                        style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Colors.white),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '최고의 목표 달성 경험을 누려보세요!',
                        style: TextStyle(fontSize: 16, color: Colors.white.withOpacity(0.7)),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 48),

                _buildBenefitItem(Icons.workspace_premium, '집중 몰입 & 추가 리워드', 'PRO 전용 테마와 챌린지 달성 시 추가 포인트 혜택을 제공합니다.'),
                _buildBenefitItem(Icons.all_inclusive, '무제한 챌린지 참여', '동시 참여 가능한 챌린지 개수 제한이 해제됩니다.'),
                _buildBenefitItem(Icons.auto_awesome, 'AI 맞춤형 습관 분석', '습관 데이터를 바탕으로 주간 AI 리포트와 피드백을 제공합니다.'),
                _buildBenefitItem(Icons.star, 'PRO 전용 프로필 배지', '프로필과 챌린지 랭킹에 골드 PRO 배지가 표시됩니다.'),
                const SizedBox(height: 32),

                const Text('요금제 선택', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)),
                const SizedBox(height: 16),
                
                if (_yearlyPackage != null)
                  _buildPlanCard(
                    isSelected: _selectedPackage?.identifier == _yearlyPackage!.identifier,
                    package: _yearlyPackage!,
                    badgeText: '2개월 무료',
                    onTap: () => setState(() => _selectedPackage = _yearlyPackage),
                  ),
                if (_yearlyPackage != null && _monthlyPackage != null)
                  const SizedBox(height: 16),
                if (_monthlyPackage != null)
                  _buildPlanCard(
                    isSelected: _selectedPackage?.identifier == _monthlyPackage!.identifier,
                    package: _monthlyPackage!,
                    onTap: () => setState(() => _selectedPackage = _monthlyPackage),
                  ),
                  
                if (_yearlyPackage == null && _monthlyPackage == null)
                  const Padding(
                    padding: EdgeInsets.all(16.0),
                    child: Text('결제 상품을 불러올 수 없습니다.', style: TextStyle(color: Colors.redAccent)),
                  ),
                  
                const SizedBox(height: 48),

                ElevatedButton(
                  onPressed: _isProcessing || _selectedPackage == null ? null : _processPurchase,
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 18),
                    backgroundColor: const Color(0xFFE5D5B5),
                    foregroundColor: Colors.black,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                  child: _isProcessing
                      ? const SizedBox(height: 24, width: 24, child: CircularProgressIndicator(color: Colors.black, strokeWidth: 3))
                      : Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: const [
                            Icon(Icons.apple, size: 24),
                            SizedBox(width: 8),
                            Text('Apple로 구독하기', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                          ],
                        ),
                ),
                const SizedBox(height: 12),
                Center(
                  child: TextButton(
                    onPressed: _isProcessing ? null : _restorePurchases,
                    child: const Text(
                      '구매 복원하기',
                      style: TextStyle(
                        color: Color(0xFFE5D5B5),
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        decoration: TextDecoration.underline,
                        decorationColor: Color(0xFFE5D5B5),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                const Center(
                  child: Text(
                    '결제 확인 시 Apple ID 계정으로 요금이 청구됩니다. 현재 구독 기간이 종료되기 최소 24시간 전에 자동 갱신을 해제하지 않으면 구독이 자동으로 갱신되며, 기기의 App Store 계정 설정에서 언제든지 관리 및 취소할 수 있습니다.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.white38, fontSize: 11, height: 1.5),
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    TextButton(
                      onPressed: () => _openTerms(context),
                      child: const Text(
                        '이용약관',
                        style: TextStyle(color: Colors.white60, fontSize: 12, decoration: TextDecoration.underline, decorationColor: Colors.white60),
                      ),
                    ),
                    const Text('·', style: TextStyle(color: Colors.white38)),
                    TextButton(
                      onPressed: () => _openPrivacyPolicy(context),
                      child: const Text(
                        '개인정보 처리방침',
                        style: TextStyle(color: Colors.white60, fontSize: 12, decoration: TextDecoration.underline, decorationColor: Colors.white60),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 32),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
