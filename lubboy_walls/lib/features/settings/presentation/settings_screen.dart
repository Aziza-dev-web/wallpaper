import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../core/config/app_config.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/theme_provider.dart';
import '../../../core/widgets/pro_badge.dart';
import '../../../l10n/locale_provider.dart';
import '../../auth/presentation/providers/auth_provider.dart';
import '../../premium/presentation/providers/premium_provider.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  bool _notificationsOn = true;

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(authStateProvider).valueOrNull;
    final isPro = ref.watch(isProUserProvider);
    final isDark = ref.watch(themeModeProvider) == ThemeMode.dark;
    final locale = ref.watch(localeProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Profil va Sozlamalar')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 90),
        children: [
          Card(
            child: ListTile(
              contentPadding: const EdgeInsets.all(14),
              leading: CircleAvatar(
                radius: 26,
                backgroundImage: user?.photoURL != null
                    ? NetworkImage(user!.photoURL!)
                    : null,
                child: user?.photoURL == null
                    ? const Icon(Icons.person_rounded)
                    : null,
              ),
              title: Text(
                user?.displayName ?? 'Mehmon foydalanuvchi',
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              subtitle: Text(
                user?.email ??
                    (AppConfig.kTestMode
                        ? 'Test rejimi faol (Firebase ulanmagan)'
                        : 'Sevimlilarni saqlash uchun Google orqali kiring'),
              ),
              trailing: user == null
                  ? FilledButton(
                      onPressed: () {
                        if (!AppConfig.isFirebaseReady) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text(
                                  'Google kirish Firebase ulanganda ishlaydi.'),
                            ),
                          );
                          return;
                        }
                        ref.read(authControllerProvider).signInWithGoogle();
                      },
                      child: const Text('Kirish'),
                    )
                  : IconButton(
                      icon: const Icon(Icons.logout_rounded),
                      onPressed: () =>
                          ref.read(authControllerProvider).signOut(),
                    ),
            ),
          ),
          const SizedBox(height: 12),
          if (!isPro)
            GestureDetector(
              onTap: () => context.push('/paywall'),
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  gradient: AppColors.primaryGradient,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: const Row(
                  children: [
                    ProBadge(),
                    SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Lubboy Walls PRO',
                            style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w800),
                          ),
                          Text(
                            '4K AMOLED • Reklamasiz • Cheksiz yuklab olish',
                            style:
                                TextStyle(color: Colors.white70, fontSize: 12),
                          ),
                        ],
                      ),
                    ),
                    Icon(Icons.chevron_right_rounded, color: Colors.white),
                  ],
                ),
              ),
            ),
          if (AppConfig.kTestMode) ...[
            const SizedBox(height: 10),
            SwitchListTile(
              secondary: const Icon(Icons.bug_report_rounded,
                  color: AppColors.proGold),
              title: const Text('Test PRO rejimi'),
              subtitle: const Text(
                  'Bepul va PRO funksiyalarni darhol solishtirib ko\'rish'),
              value: isPro,
              onChanged: (v) =>
                  ref.read(testProOverrideProvider.notifier).state = v,
            ),
          ],
          const SizedBox(height: 12),
          ListTile(
            leading:
                const Icon(Icons.auto_mode_rounded, color: AppColors.proGold),
            title: const Text('Avtomatik fon almashtirish'),
            subtitle: const Text('Har kuni / soatda yangi fon'),
            trailing: const Icon(Icons.chevron_right_rounded),
            onTap: () => context.push('/auto-wallpaper'),
          ),
          SwitchListTile(
            secondary: const Icon(Icons.dark_mode_rounded),
            title: const Text('Qorong\'u mavzu (Dark Mode)'),
            value: isDark,
            onChanged: (_) => ref.read(themeModeProvider.notifier).toggleTheme(),
          ),
          ListTile(
            leading: const Icon(Icons.language_rounded),
            title: const Text('Ilova tili'),
            trailing: DropdownButton<String>(
              value: locale.languageCode,
              underline: const SizedBox(),
              items: const [
                DropdownMenuItem(value: 'uz', child: Text('O\'zbek')),
                DropdownMenuItem(value: 'en', child: Text('English')),
                DropdownMenuItem(value: 'ru', child: Text('Русский')),
              ],
              onChanged: (v) {
                if (v != null) ref.read(localeProvider.notifier).setLocale(v);
              },
            ),
          ),
          SwitchListTile(
            secondary: const Icon(Icons.notifications_active_rounded),
            title: const Text('Yangi kolleksiya bildirishnomalari'),
            value: _notificationsOn,
            onChanged: (val) async {
              setState(() => _notificationsOn = val);
              if (!AppConfig.isFirebaseReady) return;
              if (val) {
                await FirebaseMessaging.instance
                    .subscribeToTopic('new_collections');
              } else {
                await FirebaseMessaging.instance
                    .unsubscribeFromTopic('new_collections');
              }
            },
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.privacy_tip_outlined),
            title: const Text('Maxfiylik siyosati'),
            onTap: () => launchUrl(Uri.parse(AppConstants.privacyPolicyUrl)),
          ),
          ListTile(
            leading: const Icon(Icons.feedback_outlined),
            title: const Text('Fikr bildirish'),
            onTap: () => launchUrl(Uri.parse(
                'mailto:${AppConstants.supportEmail}?subject=Lubboy%20Walls')),
          ),
          ListTile(
            leading: const Icon(Icons.info_outline_rounded),
            title: const Text('Biz haqimizda'),
            subtitle: const Text('Lubboy Walls v1.0.0 (Test Build)'),
            onTap: () => showAboutDialog(
              context: context,
              applicationName: AppConstants.appName,
              applicationVersion: '1.0.0',
              applicationLegalese: '© 2026 Lubboy Studio',
            ),
          ),
        ],
      ),
    );
  }
}
