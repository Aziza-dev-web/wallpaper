/// Ilova ishlash rejimi konfiguratsiyasi.
///
/// `kTestMode = true` bo'lganda ilova Firebase ulanmasdan ham to'liq test rejimida
/// (demo rasmlar, test PRO almashtirish, test AdMob ID'lar) ishlaydi.
/// Production'ga chiqishdan oldin `kTestMode = false` qiling va
/// `flutterfire configure` ni bajaring.
class AppConfig {
  AppConfig._();

  static const bool kTestMode = true;
  static bool isFirebaseReady = false;
}
