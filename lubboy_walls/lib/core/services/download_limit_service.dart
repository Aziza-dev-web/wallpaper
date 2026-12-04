import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../constants/app_constants.dart';

final downloadLimitServiceProvider = Provider((ref) => DownloadLimitService());

class DownloadLimitService {
  static const _countKey = 'daily_dl_count';
  static const _dateKey = 'daily_dl_date';

  String get _today => DateFormat('yyyy-MM-dd').format(DateTime.now());

  Future<int> getRemainingDownloads({required bool isPro}) async {
    if (isPro) return 999999;

    final prefs = await SharedPreferences.getInstance();
    final savedDate = prefs.getString(_dateKey);
    if (savedDate != _today) {
      await prefs.setString(_dateKey, _today);
      await prefs.setInt(_countKey, 0);
      return AppConstants.freeDailyDownloadLimit;
    }

    final used = prefs.getInt(_countKey) ?? 0;
    return (AppConstants.freeDailyDownloadLimit - used)
        .clamp(0, AppConstants.freeDailyDownloadLimit);
  }

  Future<bool> consumeDownload({required bool isPro}) async {
    if (isPro) return true;

    final remaining = await getRemainingDownloads(isPro: false);
    if (remaining <= 0) return false;

    final prefs = await SharedPreferences.getInstance();
    final used = prefs.getInt(_countKey) ?? 0;
    await prefs.setInt(_countKey, used + 1);
    return true;
  }
}
