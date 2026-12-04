import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import '../../../../core/config/app_config.dart';
import '../../../../core/constants/billing_ids.dart';
import '../../../../core/services/billing_service.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/pro_badge.dart';
import '../../../../core/widgets/state_widgets.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../providers/premium_provider.dart';

class PaywallScreen extends ConsumerStatefulWidget {
  const PaywallScreen({super.key});

  @override
  ConsumerState<PaywallScreen> createState() => _PaywallScreenState();
}

class _PaywallScreenState extends ConsumerState<PaywallScreen> {
  String _selectedProductId = BillingIds.yearlySub;
  bool _isPurchasing = false;

  static const _perks = [
    (Icons.hd_rounded, 'Eksklyuziv 4K, AMOLED va 3D kolleksiyalar'),
    (Icons.block_rounded, '100% reklamasiz — banner va pop-up yo\'q'),
    (Icons.all_inclusive_rounded, 'Cheksiz yuklab olish (kunlik limit yo\'q)'),
    (Icons.auto_mode_rounded, 'Kunlik/soatlik avtomatik fon almashtirish'),
    (Icons.new_releases_rounded, 'Har hafta yangi premium rassomlar ishlari'),
  ];

  Future<void> _onPurchasePressed(List<ProductDetails> products) async {
    // Test rejimida Google Play'siz PRO imkoniyatlarini darhol sinash
    if (AppConfig.kTestMode || !AppConfig.isFirebaseReady) {
      ref.read(testProOverrideProvider.notifier).state = true;
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Test PRO rejimi yoqildi! 👑'),
            backgroundColor: AppColors.success,
          ),
        );
        context.pop();
      }
      return;
    }

    final user = ref.read(authStateProvider).valueOrNull;
    if (user == null) {
      final signedIn =
          await ref.read(authControllerProvider).signInWithGoogle();
      if (signedIn == null) return;
    }

    final product =
        products.where((p) => p.id == _selectedProductId).firstOrNull;
    if (product == null) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content: Text('Tanlangan tarif Play Store\'dan topilmadi.')),
        );
      }
      return;
    }

    setState(() => _isPurchasing = true);
    try {
      await ref.read(billingServiceProvider).buy(product);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('$e')));
      }
    } finally {
      if (mounted) setState(() => _isPurchasing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final productsAsync = ref.watch(billingProductsProvider);
    final isPro = ref.watch(isProUserProvider);

    if (isPro) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) context.pop();
      });
    }

    return Scaffold(
      backgroundColor: AppColors.darkBackground,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.close_rounded),
          onPressed: () => context.pop(),
        ),
        actions: [
          TextButton(
            onPressed: () =>
                ref.read(billingServiceProvider).restorePurchases(),
            child: const Text('Tiklash'),
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
          children: [
            const Center(child: ProBadge()),
            const SizedBox(height: 14),
            Text(
              'Cheklovlarsiz 4K Dunyo',
              textAlign: TextAlign.center,
              style: Theme.of(context)
                  .textTheme
                  .headlineSmall
                  ?.copyWith(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 8),
            const Text(
              'Barcha eksklyuziv fonlar, reklamasiz tajriba va avtomatik fon almashtirishni oching.',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.textSecondaryDark),
            ),
            const SizedBox(height: 22),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.darkSurface,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: Colors.white10),
              ),
              child: Column(
                children: _perks.map((p) {
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 7),
                    child: Row(
                      children: [
                        Icon(p.$1, color: AppColors.proGold, size: 22),
                        const SizedBox(width: 12),
                        Expanded(
                            child: Text(p.$2,
                                style: const TextStyle(fontSize: 13.5))),
                      ],
                    ),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 22),
            productsAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (_, __) => _buildPlans(const []),
              data: _buildPlans,
            ),
            const SizedBox(height: 14),
            const Text(
              'Obuna muddati tugashidan 24 soat oldin bekor qilinmasa avtomatik yangilanadi. '
              'Obunani istalgan vaqtda Google Play -> To\'lovlar va obunalar bo\'limidan boshqarishingiz mumkin. '
              'Lifetime tarifi bir martalik to\'lovdir.',
              textAlign: TextAlign.center,
              style: TextStyle(
                  fontSize: 11, color: AppColors.textSecondaryDark, height: 1.4),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPlans(List<ProductDetails> products) {
    String priceOf(String id, String fallback) =>
        products.where((p) => p.id == id).firstOrNull?.price ?? fallback;

    return Column(
      children: [
        _PlanTile(
          title: 'Yillik obuna',
          subtitle: 'Eng foydali — har oy arzonroq',
          price: '${priceOf(BillingIds.yearlySub, "\$14.99")} / yil',
          badge: '-45% CHEGIRMA',
          selected: _selectedProductId == BillingIds.yearlySub,
          onTap: () => setState(() => _selectedProductId = BillingIds.yearlySub),
        ),
        const SizedBox(height: 10),
        _PlanTile(
          title: 'Oylik obuna',
          subtitle: 'Istalgan vaqtda bekor qilish mumkin',
          price: '${priceOf(BillingIds.monthlySub, "\$2.49")} / oy',
          selected: _selectedProductId == BillingIds.monthlySub,
          onTap: () =>
              setState(() => _selectedProductId = BillingIds.monthlySub),
        ),
        const SizedBox(height: 10),
        _PlanTile(
          title: 'Lifetime (Umrbod)',
          subtitle: 'Bir marta to\'lang — abadiy foydalaning',
          price: priceOf(BillingIds.lifetime, '\$29.99'),
          badge: 'BIR MARTA',
          selected: _selectedProductId == BillingIds.lifetime,
          onTap: () => setState(() => _selectedProductId = BillingIds.lifetime),
        ),
        const SizedBox(height: 22),
        GradientButton(
          text: _isPurchasing
              ? 'Yuklanmoqda...'
              : (AppConfig.kTestMode
                  ? '👑 Test PRO ni yoqish (Bepul sinov)'
                  : '👑 PRO obunani boshlash'),
          gradient: AppColors.proGradient,
          onPressed: _isPurchasing ? null : () => _onPurchasePressed(products),
        ),
      ],
    );
  }
}

class _PlanTile extends StatelessWidget {
  final String title;
  final String subtitle;
  final String price;
  final String? badge;
  final bool selected;
  final VoidCallback onTap;

  const _PlanTile({
    required this.title,
    required this.subtitle,
    required this.price,
    this.badge,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: selected
              ? AppColors.proGold.withValues(alpha: 0.12)
              : AppColors.darkSurface,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: selected ? AppColors.proGold : Colors.white12,
            width: selected ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            Icon(
              selected
                  ? Icons.check_circle_rounded
                  : Icons.radio_button_unchecked_rounded,
              color: selected ? AppColors.proGold : Colors.white38,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(title,
                          style: const TextStyle(
                              fontWeight: FontWeight.w700, fontSize: 15)),
                      if (badge != null) ...[
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 7, vertical: 2),
                          decoration: BoxDecoration(
                            color: AppColors.proGold,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            badge!,
                            style: const TextStyle(
                              color: Colors.black,
                              fontWeight: FontWeight.w800,
                              fontSize: 10,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(subtitle,
                      style: const TextStyle(
                          fontSize: 12, color: AppColors.textSecondaryDark)),
                ],
              ),
            ),
            Text(
              price,
              style: const TextStyle(
                fontWeight: FontWeight.w800,
                fontSize: 14,
                color: AppColors.proGold,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
