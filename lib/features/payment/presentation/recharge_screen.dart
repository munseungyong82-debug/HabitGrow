import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:purchases_flutter/purchases_flutter.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:habit_party/core/services/payment_service.dart';

class RechargeScreen extends ConsumerStatefulWidget {
  const RechargeScreen({super.key});

  @override
  ConsumerState<RechargeScreen> createState() => _RechargeScreenState();
}

class _RechargeScreenState extends ConsumerState<RechargeScreen> {
  bool _isLoading = true;
  bool _isProcessing = false;
  
  Package? _selectedPackage;
  List<Package> _pointPackages = [];
  Package? _resurrectionTicket;

  @override
  void initState() {
    super.initState();
    _fetchPointShop();
  }

  Future<void> _fetchPointShop() async {
    final paymentService = ref.read(paymentServiceProvider);
    
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      await paymentService.login(user.uid);
    }

    try {
      // Get all offerings
      final offerings = await Purchases.getOfferings();
      
      // Look for our specific point_shop offering
      final pointShop = offerings.all['point_shop'];
      
      if (pointShop != null && pointShop.availablePackages.isNotEmpty) {
        final List<Package> points = [];
        for (var package in pointShop.availablePackages) {
          if (package.identifier.startsWith('point_')) {
            points.add(package);
          } else if (package.identifier == 'ticket_1') {
            _resurrectionTicket = package;
          }
        }
        
        // Sort points by price ascending
        points.sort((a, b) => a.storeProduct.price.compareTo(b.storeProduct.price));
        
        setState(() {
          _pointPackages = points;
          if (points.isNotEmpty) {
            _selectedPackage = points.first; // Default selection
          }
          _isLoading = false;
        });
      } else {
        setState(() {
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      print('Failed to load point shop: $e');
    }
  }

  Future<void> _processPayment() async {
    if (_selectedPackage == null) return;

    setState(() {
      _isProcessing = true;
    });

    try {
      final purchaseResult = await Purchases.purchasePackage(_selectedPackage!);
      
      // If purchase succeeds, RevenueCat handles the receipt.
      // We manually add points in Firestore as it's a consumable.
      // Note: For production, a Firebase Extension or Cloud Function webhook is safer!
      
      final user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        final batch = FirebaseFirestore.instance.batch();
        final userRef = FirebaseFirestore.instance.collection('users').doc(user.uid);
        
        // Extract amount from identifier (e.g. 'point_5000' -> 5000)
        int amountToAdd = 0;
        final id = _selectedPackage!.identifier;
        if (id.startsWith('point_')) {
          amountToAdd = int.tryParse(id.replaceAll('point_', '')) ?? 0;
        }

        if (amountToAdd > 0) {
          batch.update(userRef, {'points': FieldValue.increment(amountToAdd)});
          
          final txRef = userRef.collection('transactions').doc();
          batch.set(txRef, {
            'id': txRef.id,
            'amount': amountToAdd,
            'type': 'charge',
            'title': '포인트 앱내결제 충전',
            'createdAt': FieldValue.serverTimestamp(),
          });

          await batch.commit();
          
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('결제 성공! $amountToAdd P가 충전되었습니다.')),
            );
            Navigator.pop(context);
          }
        } else if (id == 'ticket_1') {
          // Add ticket to user inventory (example field)
          batch.update(userRef, {'resurrectionTickets': FieldValue.increment(1)});
          await batch.commit();
          
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('부활권 구매 성공!')),
            );
            Navigator.pop(context);
          }
        }
      }
    } catch (e) {
      print('Purchase error: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('결제를 취소했거나 오류가 발생했습니다.')),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isProcessing = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0D0D1A),
      appBar: AppBar(
        backgroundColor: const Color(0xFF171721),
        title: const Text('포인트 충전소', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: SafeArea(
        child: _isLoading 
        ? const Center(child: CircularProgressIndicator(color: Color(0xFFE5D5B5)))
        : Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                '충전하실 패키지를\n선택해 주세요',
                style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.white, height: 1.3),
              ),
              const SizedBox(height: 32),
              
              if (_pointPackages.isEmpty)
                const Expanded(
                  child: Center(
                    child: Text('상점 상품을 불러올 수 없습니다.', style: TextStyle(color: Colors.redAccent)),
                  ),
                )
              else
                Expanded(
                  child: GridView.builder(
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      childAspectRatio: 1.2,
                      crossAxisSpacing: 16,
                      mainAxisSpacing: 16,
                    ),
                    itemCount: _pointPackages.length + (_resurrectionTicket != null ? 1 : 0),
                    itemBuilder: (context, index) {
                      
                      final bool isTicket = index == _pointPackages.length;
                      final package = isTicket ? _resurrectionTicket! : _pointPackages[index];
                      final isSelected = _selectedPackage?.identifier == package.identifier;
                      
                      return GestureDetector(
                        onTap: () {
                          setState(() {
                            _selectedPackage = package;
                          });
                        },
                        child: Container(
                          decoration: BoxDecoration(
                            color: isSelected ? const Color(0xFFE5D5B5).withOpacity(0.15) : const Color(0xFF1E1E2C),
                            border: Border.all(
                              color: isSelected ? const Color(0xFFE5D5B5) : Colors.white12,
                              width: 2,
                            ),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                isTicket ? Icons.healing : Icons.monetization_on, 
                                color: isTicket ? Colors.redAccent : Colors.amber, 
                                size: 32
                              ),
                              const SizedBox(height: 8),
                              Text(
                                package.storeProduct.title,
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                  color: isSelected ? const Color(0xFFE5D5B5) : Colors.white70,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                package.storeProduct.priceString,
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
              
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFF1E1E2C),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.info_outline, color: Colors.white54, size: 20),
                    SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        '포인트는 챌린지 참여 시 예치금으로 사용되며, 애플 정책상 결제 취소 및 환불은 App Store를 통해서만 가능합니다.',
                        style: TextStyle(color: Colors.white54, fontSize: 13, height: 1.4),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              ElevatedButton(
                onPressed: _isProcessing || _selectedPackage == null ? null : _processPayment,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 18),
                  backgroundColor: const Color(0xFFE5D5B5),
                  foregroundColor: Colors.black,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  elevation: 0,
                ),
                child: _isProcessing
                      ? const SizedBox(height: 24, width: 24, child: CircularProgressIndicator(color: Colors.black, strokeWidth: 3))
                      : Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.apple, size: 24),
                            const SizedBox(width: 8),
                            Text(
                              _selectedPackage != null ? '${_selectedPackage!.storeProduct.priceString} 결제하기' : '선택해주세요',
                              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                            ),
                          ],
                        ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
