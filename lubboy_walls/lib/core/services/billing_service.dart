import 'dart:async';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import '../config/app_config.dart';
import '../constants/billing_ids.dart';

final billingServiceProvider = Provider<BillingService>((ref) {
  final service = BillingService();
  ref.onDispose(service.dispose);
  return service;
});

class BillingService {
  final InAppPurchase _iap = InAppPurchase.instance;
  StreamSubscription<List<PurchaseDetails>>? _subscription;
  final _statusController = StreamController<String>.broadcast();

  Stream<String> get statusMessages => _statusController.stream;

  Future<void> initialize() async {
    if (AppConfig.kTestMode || !AppConfig.isFirebaseReady) return;

    final available = await _iap.isAvailable();
    if (!available) return;

    _subscription ??= _iap.purchaseStream.listen(
      _onPurchaseUpdated,
      onError: (e) => _statusController.add('To\'lov xatoligi: $e'),
    );
  }

  Future<List<ProductDetails>> fetchProducts() async {
    if (AppConfig.kTestMode || !AppConfig.isFirebaseReady) return [];

    final available = await _iap.isAvailable();
    if (!available) return [];

    final response = await _iap.queryProductDetails(BillingIds.allIds);
    if (response.error != null) {
      throw Exception(response.error!.message);
    }
    return response.productDetails;
  }

  Future<void> buy(ProductDetails product) async {
    if (FirebaseAuth.instance.currentUser == null) {
      throw Exception(
          'Xaridni hisobingizga bog\'lash uchun avval Google orqali kiring.');
    }
    final purchaseParam = PurchaseParam(productDetails: product);
    await _iap.buyNonConsumable(purchaseParam: purchaseParam);
  }

  Future<void> restorePurchases() async {
    if (AppConfig.kTestMode) {
      _statusController.add('Test rejimida xaridlar tiklandi.');
      return;
    }
    await _iap.restorePurchases();
  }

  Future<void> _onPurchaseUpdated(List<PurchaseDetails> purchases) async {
    for (final purchase in purchases) {
      switch (purchase.status) {
        case PurchaseStatus.pending:
          _statusController.add('To\'lov tasdiqlanmoqda...');
        case PurchaseStatus.error:
          _statusController
              .add('To\'lov amalga oshmadi: ${purchase.error?.message}');
        case PurchaseStatus.canceled:
          _statusController.add('To\'lov bekor qilindi.');
        case PurchaseStatus.purchased:
        case PurchaseStatus.restored:
          final verified = await _verifyOnServer(purchase);
          if (verified) {
            if (purchase.pendingCompletePurchase) {
              await _iap.completePurchase(purchase);
            }
            _statusController.add('Tabriklaymiz! PRO obuna faollashtirildi 👑');
          } else {
            _statusController.add('Xaridni serverda tasdiqlab bo\'lmadi.');
          }
      }
    }
  }

  Future<bool> _verifyOnServer(PurchaseDetails purchase) async {
    try {
      final callable = FirebaseFunctions.instance
          .httpsCallable('verifyGooglePlayPurchase');
      final res = await callable.call<Map<String, dynamic>>({
        'productId': purchase.productID,
        'purchaseToken': purchase.verificationData.serverVerificationData,
        'isSubscription': BillingIds.isSubscription(purchase.productID),
      });
      return res.data['verified'] == true;
    } catch (_) {
      return false;
    }
  }

  void dispose() {
    _subscription?.cancel();
    _statusController.close();
  }
}
