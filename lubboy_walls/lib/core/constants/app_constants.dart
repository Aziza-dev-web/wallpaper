import 'package:flutter/material.dart';

class AppConstants {
  AppConstants._();

  static const String appName = 'Lubboy Walls';
  static const int freeDailyDownloadLimit = 5;
  static const int interstitialEveryNViews = 5;
  static const int pageSize = 20;

  static const String privacyPolicyUrl = 'https://lubboywalls.uz/privacy';
  static const String supportEmail = 'support@lubboywalls.uz';

  static const List<String> filterColorHexes = [
    '#000000',
    '#1E3A8A',
    '#7C3AED',
    '#EC4899',
    '#EF4444',
    '#F59E0B',
    '#10B981',
    '#FFFFFF',
  ];

  static const List<CategoryMeta> categories = [
    CategoryMeta(
      id: 'nature',
      uz: 'Tabiat',
      en: 'Nature',
      ru: 'Природа',
      icon: Icons.landscape_rounded,
      color: Color(0xFF16A34A),
    ),
    CategoryMeta(
      id: 'cars',
      uz: 'Avtomobil',
      en: 'Cars',
      ru: 'Автомобили',
      icon: Icons.directions_car_rounded,
      color: Color(0xFFDC2626),
    ),
    CategoryMeta(
      id: 'anime',
      uz: 'Anime',
      en: 'Anime',
      ru: 'Аниме',
      icon: Icons.auto_awesome_rounded,
      color: Color(0xFFEC4899),
    ),
    CategoryMeta(
      id: 'minimal',
      uz: 'Minimal',
      en: 'Minimal',
      ru: 'Минимал',
      icon: Icons.crop_square_rounded,
      color: Color(0xFF64748B),
    ),
    CategoryMeta(
      id: 'abstract',
      uz: 'Abstrakt',
      en: 'Abstract',
      ru: 'Абстракт',
      icon: Icons.blur_on_rounded,
      color: Color(0xFF7C3AED),
    ),
    CategoryMeta(
      id: 'amoled',
      uz: 'Qorong\'u / AMOLED',
      en: 'Dark / AMOLED',
      ru: 'Тёмные / AMOLED',
      icon: Icons.dark_mode_rounded,
      color: Color(0xFF1F2937),
    ),
    CategoryMeta(
      id: 'cities',
      uz: 'Shaharlar',
      en: 'Cities',
      ru: 'Города',
      icon: Icons.location_city_rounded,
      color: Color(0xFF2563EB),
    ),
    CategoryMeta(
      id: 'space',
      uz: 'Kosmos',
      en: 'Space',
      ru: 'Космос',
      icon: Icons.rocket_launch_rounded,
      color: Color(0xFF4F46E5),
    ),
    CategoryMeta(
      id: 'animals',
      uz: 'Hayvonlar',
      en: 'Animals',
      ru: 'Животные',
      icon: Icons.pets_rounded,
      color: Color(0xFFD97706),
    ),
    CategoryMeta(
      id: 'sport',
      uz: 'Sport',
      en: 'Sport',
      ru: 'Спорт',
      icon: Icons.sports_soccer_rounded,
      color: Color(0xFF059669),
    ),
    CategoryMeta(
      id: 'motivation',
      uz: 'Motivatsiya',
      en: 'Motivation',
      ru: 'Мотивация',
      icon: Icons.bolt_rounded,
      color: Color(0xFFEAB308),
    ),
  ];
}

class CategoryMeta {
  final String id;
  final String uz;
  final String en;
  final String ru;
  final IconData icon;
  final Color color;

  const CategoryMeta({
    required this.id,
    required this.uz,
    required this.en,
    required this.ru,
    required this.icon,
    required this.color,
  });

  String title(String langCode) => switch (langCode) {
        'en' => en,
        'ru' => ru,
        _ => uz,
      };
}
