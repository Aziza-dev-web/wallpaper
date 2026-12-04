class BillingIds {
  BillingIds._();

  static const String monthlySub = 'lubboy_pro_monthly';
  static const String yearlySub = 'lubboy_pro_yearly';
  static const String lifetime = 'lubboy_pro_lifetime';

  static const Set<String> allIds = {monthlySub, yearlySub, lifetime};

  static bool isSubscription(String productId) =>
      productId == monthlySub || productId == yearlySub;
}
