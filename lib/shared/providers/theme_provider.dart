import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:skinglow/core/constants/app_constants.dart';
import 'package:skinglow/core/utils/app_logger.dart';

/// Theme mode provider for dark/light switching
final themeProvider = StateNotifierProvider<ThemeNotifier, ThemeMode>((ref) {
  return ThemeNotifier();
});

class ThemeNotifier extends StateNotifier<ThemeMode> {
  static const String _themeModeKey = 'themeMode';
  
  ThemeNotifier() : super(ThemeMode.system) {
    _loadTheme();
  }

  /// Load saved theme preference synchronously
  void _loadTheme() {
    try {
      if (Hive.isBoxOpen(AppConstants.settingsBox)) {
        final box = Hive.box(AppConstants.settingsBox);
        final savedMode = box.get(_themeModeKey, defaultValue: 'system') as String;
        
        switch (savedMode) {
          case 'light':
            state = ThemeMode.light;
            break;
          case 'dark':
            state = ThemeMode.dark;
            break;
          default:
            state = ThemeMode.system;
        }
        
        AppLogger.log('Theme loaded: $savedMode');
      } else {
        AppLogger.log('Settings box not open, using system theme');
        state = ThemeMode.system;
      }
    } catch (e) {
      AppLogger.log('Error loading theme: $e');
      state = ThemeMode.system;
    }
  }

  /// Get if currently in dark mode (considering system theme)
  bool isDark(BuildContext context) {
    if (state == ThemeMode.system) {
      final brightness = SchedulerBinding.instance.platformDispatcher.platformBrightness;
      return brightness == Brightness.dark;
    }
    return state == ThemeMode.dark;
  }

  /// Toggle between light and dark theme (doesn't use system)
  Future<void> toggleTheme(BuildContext context) async {
    final currentlyDark = isDark(context);
    final newMode = currentlyDark ? ThemeMode.light : ThemeMode.dark;
    state = newMode;
    await _saveTheme();
    AppLogger.log('Theme toggled to: ${newMode.name}');
  }

  /// Set specific theme mode
  Future<void> setTheme(ThemeMode mode) async {
    if (state != mode) {
      state = mode;
      await _saveTheme();
      AppLogger.log('Theme set to: ${mode.name}');
    }
  }
  
  /// Set to system theme
  Future<void> useSystemTheme() async {
    state = ThemeMode.system;
    await _saveTheme();
    AppLogger.log('Theme set to: system');
  }

  /// Save theme preference to Hive
  Future<void> _saveTheme() async {
    try {
      if (Hive.isBoxOpen(AppConstants.settingsBox)) {
        final box = Hive.box(AppConstants.settingsBox);
        await box.put(_themeModeKey, state.name);
        await box.flush(); // Force write to disk
        AppLogger.log('Theme saved to Hive: ${state.name}');
      } else {
        AppLogger.log('Settings box not open, cannot save theme');
      }
    } catch (e) {
      AppLogger.log('Error saving theme: $e');
    }
  }
}