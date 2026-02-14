import 'package:hive/hive.dart';

part 'app_settings.g.dart';

@HiveType(typeId: 5)
class AppSettings extends HiveObject {
  @HiveField(0)
  bool notificationsEnabled;

  @HiveField(1)
  String morningReminderTime;

  @HiveField(2)
  String nightReminderTime;

  @HiveField(3)
  String theme; // 'light', 'dark', 'auto'

  @HiveField(4)
  bool showAffirmations;

  AppSettings({
    this.notificationsEnabled = false,
    this.morningReminderTime = '07:00',
    this.nightReminderTime = '21:00',
    this.theme = 'light',
    this.showAffirmations = true,
  });

  AppSettings copyWith({
    bool? notificationsEnabled,
    String? morningReminderTime,
    String? nightReminderTime,
    String? theme,
    bool? showAffirmations,
  }) {
    return AppSettings(
      notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
      morningReminderTime: morningReminderTime ?? this.morningReminderTime,
      nightReminderTime: nightReminderTime ?? this.nightReminderTime,
      theme: theme ?? this.theme,
      showAffirmations: showAffirmations ?? this.showAffirmations,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'notificationsEnabled': notificationsEnabled,
      'morningReminderTime': morningReminderTime,
      'nightReminderTime': nightReminderTime,
      'theme': theme,
      'showAffirmations': showAffirmations,
    };
  }

  factory AppSettings.fromJson(Map<String, dynamic> json) {
    return AppSettings(
      notificationsEnabled: json['notificationsEnabled'] as bool? ?? false,
      morningReminderTime: json['morningReminderTime'] as String? ?? '07:00',
      nightReminderTime: json['nightReminderTime'] as String? ?? '21:00',
      theme: json['theme'] as String? ?? 'light',
      showAffirmations: json['showAffirmations'] as bool? ?? true,
    );
  }
}