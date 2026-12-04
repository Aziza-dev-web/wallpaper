import 'package:flutter/foundation.dart';
import '../config/app_config.dart';

class AdUnitIds {
  AdUnitIds._();

  /// Test rejimda va Debug build'da Google'ning rasmiy Test ID'lari ishlatiladi
  static bool get _useTestAds => !kReleaseMode || AppConfig.kTestMode;

  static String get bannerAdUnitId => _useTestAds
      ? 'ca-app-pub-3940256099942544/6300978111'
      : 'ca-app-pub-XXXXXXXXXXXXXXXX/1111111111';

  static String get interstitialAdUnitId => _useTestAds
      ? 'ca-app-pub-3940256099942544/1033173712'
      : 'ca-app-pub-XXXXXXXXXXXXXXXX/2222222222';
}
