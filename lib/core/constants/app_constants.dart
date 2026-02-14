/// General app constants
class AppConstants {
  AppConstants._();

  // Storage Keys
  static const String encryptionKeyName = 'skinglow_encryption_key';
  
  // Hive Box Names
  static const String userBox = 'user_box';
  static const String productsBox = 'products_box';
  static const String routinesBox = 'routines_box';
  static const String skinLogsBox = 'skin_logs_box';
  static const String achievementsBox = 'achievements_box';
  static const String settingsBox = 'settings_box';
  
  // Photo Storage
  static const String photoDirectory = 'skin_photos';
  static const int maxPhotoSizeKB = 1024; // 1MB
  static const int photoQuality = 85;
  
  // Defaults
  static const String defaultMorningTime = '07:00';
  static const String defaultNightTime = '21:00';
  static const int minStreakForBadge = 7;
  static const int minProductsForBadge = 10;
  static const int minLogsForBadge = 10;
  
  // Achievement IDs
  static const String achIdFirstRoutine = 'first_routine';
  static const String achIdWeekStreak = 'week_streak';
  static const String achIdMonthStreak = 'month_streak';
  static const String achIdProductCollector = 'product_collector';
  static const String achIdSkinLogger = 'skin_logger';
  
  // Animation Durations (milliseconds)
  static const int animationDurationShort = 200;
  static const int animationDurationMedium = 300;
  static const int animationDurationLong = 500;
  
  // UI Constants
  static const double borderRadiusSmall = 8.0;
  static const double borderRadiusMedium = 16.0;
  static const double borderRadiusLarge = 24.0;
  
  static const double spacingXS = 4.0;
  static const double spacingSM = 8.0;
  static const double spacingMD = 16.0;
  static const double spacingLG = 24.0;
  static const double spacingXL = 32.0;
  
  // Periods
  static const String periodMorning = 'morning';
  static const String periodNight = 'night';
}