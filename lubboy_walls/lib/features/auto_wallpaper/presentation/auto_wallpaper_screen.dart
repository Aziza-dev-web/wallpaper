import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/services/auto_wallpaper_worker.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/pro_badge.dart';
import '../../../core/widgets/state_widgets.dart';
import '../../premium/presentation/providers/premium_provider.dart';

class AutoWallpaperScreen extends ConsumerStatefulWidget {
  const AutoWallpaperScreen({super.key});

  @override
  ConsumerState<AutoWallpaperScreen> createState() =>
      _AutoWallpaperScreenState();
}

class _AutoWallpaperScreenState extends ConsumerState<AutoWallpaperScreen> {
  bool _enabled = false;
  int _hours = 24;
  String _category = 'amoled';
  int _target = 3;

  @override
  void initState() {
    super.initState();
    _loadPrefs();
  }

  Future<void> _loadPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _enabled = prefs.getBool('auto_wall_enabled') ?? false;
      _hours = prefs.getInt('auto_wall_hours') ?? 24;
      _category = prefs.getString('auto_wall_category') ?? 'amoled';
      _target = prefs.getInt('auto_wall_target') ?? 3;
    });
  }

  Future<void> _saveSettings() async {
    final isPro = ref.read(isProUserProvider);
    if (!isPro) {
      context.push('/paywall');
      return;
    }

    if (_enabled) {
      await AutoWallpaperScheduler.schedule(
        frequency: Duration(hours: _hours),
        category: _category,
        targetScreen: _target,
      );
    } else {
      await AutoWallpaperScheduler.cancel();
    }

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(_enabled
              ? 'Avtomatik fon har $_hours soatda yangilanadi!'
              : 'Avtomatik fon o\'chirildi.'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isPro = ref.watch(isProUserProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Avtomatik fon'),
        actions: const [
          Padding(padding: EdgeInsets.only(right: 14), child: ProBadge())
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          SwitchListTile(
            title: const Text('Avtomatik almashtirishni yoqish'),
            subtitle: const Text(
                'Telefon ekraningiz belgilangan vaqtda o\'zi yangilanadi'),
            value: _enabled,
            onChanged: (v) => setState(() => _enabled = v),
          ),
          const SizedBox(height: 14),
          const Text('Yangilanish oralig\'i',
              style: TextStyle(fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          SegmentedButton<int>(
            segments: const [
              ButtonSegment(value: 1, label: Text('Har soat')),
              ButtonSegment(value: 6, label: Text('6 soat')),
              ButtonSegment(value: 24, label: Text('Har kuni')),
            ],
            selected: {_hours},
            onSelectionChanged: (v) => setState(() => _hours = v.first),
          ),
          const SizedBox(height: 20),
          const Text('Kategoriya',
              style: TextStyle(fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          DropdownButtonFormField<String>(
            value: _category,
            decoration: InputDecoration(
              filled: true,
              fillColor: AppColors.darkCard,
              border:
                  OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
            ),
            items: AppConstants.categories
                .map((c) => DropdownMenuItem(value: c.id, child: Text(c.uz)))
                .toList(),
            onChanged: (v) => setState(() => _category = v ?? 'amoled'),
          ),
          const SizedBox(height: 28),
          GradientButton(
            text: isPro ? 'Sozlamalarni saqlash' : '👑 PRO bilan faollashtirish',
            gradient: isPro ? AppColors.primaryGradient : AppColors.proGradient,
            onPressed: _saveSettings,
          ),
        ],
      ),
    );
  }
}
