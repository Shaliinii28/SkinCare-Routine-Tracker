import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'dart:convert';
import 'dart:typed_data';
import '../models/user_profile.dart';
import '../models/product.dart';
import '../models/routine.dart';
import '../models/skin_log.dart';
import '../models/achievement.dart';
import '../models/app_settings.dart';
import '../../core/constants/app_constants.dart';
import 'package:skinglow/core/utils/app_logger.dart';

/// Service for initializing and managing Hive database with encryption
class HiveService {
  static final HiveService _instance = HiveService._internal();
  factory HiveService() => _instance;
  HiveService._internal();

  final FlutterSecureStorage _secureStorage = const FlutterSecureStorage();
  bool _initialized = false;

  /// Initialize Hive with encryption
  Future<void> initialize() async {
    if (_initialized) return;

    try {
      // STEP 1: Initialize Hive
      await Hive.initFlutter();
      AppLogger.log('Hive initialized');

      // STEP 2: Register ALL adapters BEFORE opening any boxes
      if (!Hive.isAdapterRegistered(0)) {
        Hive.registerAdapter(UserProfileAdapter());
        AppLogger.log('UserProfile adapter registered');
      }
      if (!Hive.isAdapterRegistered(1)) {
        Hive.registerAdapter(ProductAdapter());
        AppLogger.log('Product adapter registered');
      }
      if (!Hive.isAdapterRegistered(2)) {
        Hive.registerAdapter(RoutineAdapter());
        AppLogger.log('Routine adapter registered');
      }
      if (!Hive.isAdapterRegistered(3)) {
        Hive.registerAdapter(SkinLogAdapter());
        AppLogger.log('SkinLog adapter registered');
      }
      if (!Hive.isAdapterRegistered(4)) {
        Hive.registerAdapter(AchievementAdapter());
        AppLogger.log('Achievement adapter registered');
      }
      if (!Hive.isAdapterRegistered(5)) {
        Hive.registerAdapter(AppSettingsAdapter());
        AppLogger.log('AppSettings adapter registered');
      }

      // STEP 3: Get encryption key
      final encryptionKey = await _getEncryptionKey();
      AppLogger.log('Encryption key obtained');

      // STEP 4: Open encrypted boxes for user data
      try {
        await Hive.openBox<UserProfile>(
          AppConstants.userBox,
          encryptionCipher: HiveAesCipher(encryptionKey),
        );
        AppLogger.log('User box opened');
      } catch (e) {
        AppLogger.log('User box error: $e');
      }

      try {
        await Hive.openBox<Product>(
          AppConstants.productsBox,
          encryptionCipher: HiveAesCipher(encryptionKey),
        );
        AppLogger.log('Products box opened');
      } catch (e) {
        AppLogger.log('Products box error: $e');
      }

      try {
        await Hive.openBox<Routine>(
          AppConstants.routinesBox,
          encryptionCipher: HiveAesCipher(encryptionKey),
        );
        AppLogger.log('Routines box opened');
      } catch (e) {
        AppLogger.log('Routines box error: $e');
      }

      try {
        await Hive.openBox<SkinLog>(
          AppConstants.skinLogsBox,
          encryptionCipher: HiveAesCipher(encryptionKey),
        );
        AppLogger.log('Skin logs box opened');
      } catch (e) {
        AppLogger.log('Skin logs box error: $e');
      }

      try {
        await Hive.openBox<Achievement>(
          AppConstants.achievementsBox,
          encryptionCipher: HiveAesCipher(encryptionKey),
        );
        AppLogger.log('Achievements box opened');
      } catch (e) {
        AppLogger.log('Achievements box error: $e');
      }

      try {
        // Open settings box as untyped for simple key-value storage
        await Hive.openBox(
          AppConstants.settingsBox,
          encryptionCipher: HiveAesCipher(encryptionKey),
        );
        AppLogger.log('Settings box opened');
      } catch (e) {
        AppLogger.log('Settings box error: $e');
      }

      _initialized = true;
      AppLogger.log('Hive initialization complete');
    } catch (e) {
      AppLogger.log('Fatal Hive initialization error: $e');
      rethrow;
    }
  }

  /// Get or generate encryption key
  Future<Uint8List> _getEncryptionKey() async {
    try {
      // Try to get existing key
      String? keyString = await _secureStorage.read(
        key: AppConstants.encryptionKeyName,
      );

      if (keyString == null) {
        // Generate new 256-bit key
        final key = Hive.generateSecureKey();
        keyString = base64Url.encode(key);
        
        // Save to secure storage
        await _secureStorage.write(
          key: AppConstants.encryptionKeyName,
          value: keyString,
        );
        
        AppLogger.log('New encryption key generated');
        return Uint8List.fromList(key);
      }

      // Return existing key
      AppLogger.log('Existing encryption key loaded');
      return Uint8List.fromList(base64Url.decode(keyString));
    } catch (e) {
      AppLogger.log('Encryption key error: $e');
      // Fallback: generate temporary key (not persisted)
      return Uint8List.fromList(Hive.generateSecureKey());
    }
  }

  /// Get box instances (with null safety)
  Box<UserProfile> get userBox {
    try {
      return Hive.box<UserProfile>(AppConstants.userBox);
    } catch (e) {
      throw Exception('User box not initialized: $e');
    }
  }

  Box<Product> get productsBox {
    try {
      return Hive.box<Product>(AppConstants.productsBox);
    } catch (e) {
      throw Exception('Products box not initialized: $e');
    }
  }

  Box<Routine> get routinesBox {
    try {
      return Hive.box<Routine>(AppConstants.routinesBox);
    } catch (e) {
      throw Exception('Routines box not initialized: $e');
    }
  }

  Box<SkinLog> get skinLogsBox {
    try {
      return Hive.box<SkinLog>(AppConstants.skinLogsBox);
    } catch (e) {
      throw Exception('Skin logs box not initialized: $e');
    }
  }

  Box<Achievement> get achievementsBox {
    try {
      return Hive.box<Achievement>(AppConstants.achievementsBox);
    } catch (e) {
      throw Exception('Achievements box not initialized: $e');
    }
  }

  Box get settingsBox {
    try {
      return Hive.box(AppConstants.settingsBox);
    } catch (e) {
      throw Exception('Settings box not initialized: $e');
    }
  }

  /// Close all boxes (call on app dispose)
  Future<void> close() async {
    try {
      await Hive.close();
      _initialized = false;
      AppLogger.log('Hive closed');
    } catch (e) {
      AppLogger.log('Error closing Hive: $e');
    }
  }

  /// Delete all data (for testing or user data deletion)
  Future<void> deleteAllData() async {
    try {
      await userBox.clear();
      await productsBox.clear();
      await routinesBox.clear();
      await skinLogsBox.clear();
      await achievementsBox.clear();
      await settingsBox.clear();
      AppLogger.log('All data deleted');
    } catch (e) {
      AppLogger.log('Error deleting data: $e');
    }
  }
}