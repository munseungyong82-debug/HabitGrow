import 'dart:io';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:purchases_flutter/purchases_flutter.dart';
import 'package:firebase_auth/firebase_auth.dart';

final paymentServiceProvider = Provider<PaymentService>((ref) {
  return PaymentService();
});

class PaymentService {
  // Replace with your RevenueCat API Keys
  static const _appleApiKey = 'appl_XxLapGfJIeiJocDACwiOoKEfeco';
  static const _googleApiKey = 'goog_kPegJVolieJwvNFJObUvjSUhSWi';
  
  bool _isConfigured = false;

  Future<void> init() async {
    if (_isConfigured) return;

    await Purchases.setLogLevel(LogLevel.debug);

    if (Platform.isIOS || Platform.isMacOS) {
      await Purchases.configure(PurchasesConfiguration(_appleApiKey)
        ..appUserID = FirebaseAuth.instance.currentUser?.uid);
      _isConfigured = true;
    } else if (Platform.isAndroid) {
      await Purchases.configure(PurchasesConfiguration(_googleApiKey)
        ..appUserID = FirebaseAuth.instance.currentUser?.uid);
      _isConfigured = true;
    }
  }

  /// Login to RevenueCat with Firebase User ID
  Future<void> login(String uid) async {
    if (!_isConfigured) await init();
    try {
      await Purchases.logIn(uid);
    } catch (e) {
      print('RevenueCat login error: $e');
    }
  }

  /// Logout from RevenueCat
  Future<void> logout() async {
    if (!_isConfigured) await init();
    try {
      await Purchases.logOut();
    } catch (e) {
      print('RevenueCat logout error: $e');
    }
  }

  /// Fetch all offerings
  Future<Offerings?> getOfferings() async {
    if (!_isConfigured) await init();
    try {
      final offerings = await Purchases.getOfferings();
      return offerings;
    } catch (e) {
      print('Failed to get offerings: $e');
      return null;
    }
  }

  /// Purchase a package
  Future<bool> purchasePackage(Package package) async {
    if (!_isConfigured) await init();
    try {
      final purchaseResult = await Purchases.purchasePackage(package);
      return _checkIsPro(purchaseResult.customerInfo);
    } catch (e) {
      print('Purchase failed: $e');
      return false;
    }
  }

  /// Restore previous purchases
  Future<bool> restorePurchases() async {
    if (!_isConfigured) await init();
    try {
      final customerInfo = await Purchases.restorePurchases();
      return _checkIsPro(customerInfo);
    } catch (e) {
      print('Restore purchases failed: $e');
      return false;
    }
  }

  /// Check if the user is PRO (Has entitlement)
  Future<bool> checkProStatus() async {
    if (!_isConfigured) await init();
    try {
      final customerInfo = await Purchases.getCustomerInfo();
      return _checkIsPro(customerInfo);
    } catch (e) {
      return false;
    }
  }

  bool _checkIsPro(CustomerInfo customerInfo) {
    // Check if the entitlement 'habitgrow_pro' is active
    if (customerInfo.entitlements.all['habitgrow_pro'] != null &&
        customerInfo.entitlements.all['habitgrow_pro']!.isActive) {
      return true;
    }
    return false;
  }
}
