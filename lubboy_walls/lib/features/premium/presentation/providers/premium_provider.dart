import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import '../../../../core/config/app_config.dart';
import '../../../../core/services/billing_service.dart';

/// Test rejimida PRO holatini 1 bosishda sinab ko'rish uchun lokal switch
final testProOverrideProvider = StateProvider<bool>((ref) => false);

final proStatusStreamProvider = StreamProvider<bool>((ref) {
  if (AppConfig.kTestMode || !AppConfig.isFirebaseReady) {
    return Stream.value(ref.watch(testProOverrideProvider));
  }

  return FirebaseAuth.instance.authStateChanges().asyncExpand((user) {
    if (user == null) return Stream.value(false);

    return FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .snapshots()
        .map((doc) {
      final data = doc.data();
      if (data == null || data['isPro'] != true) return false;

      final expiresAt = (data['proExpiresAt'] as Timestamp?)?.toDate();
      if (expiresAt != null && expiresAt.isBefore(DateTime.now())) {
        return false;
      }
      return true;
    });
  });
});

final isProUserProvider = Provider<bool>((ref) {
  if (AppConfig.kTestMode || !AppConfig.isFirebaseReady) {
    return ref.watch(testProOverrideProvider);
  }
  return ref.watch(proStatusStreamProvider).valueOrNull ?? false;
});

final billingProductsProvider =
    FutureProvider.autoDispose<List<ProductDetails>>((ref) async {
  final billing = ref.read(billingServiceProvider);
  await billing.initialize();
  return billing.fetchProducts();
});
