import 'package:uuid/uuid.dart';
import '../models/skin_log.dart';
import '../local/hive_service.dart';
import '../../core/utils/date_utils.dart' as app_date_utils;

/// Repository for managing skin logs
class SkinLogRepository {
  final HiveService _hiveService = HiveService();
  final Uuid _uuid = const Uuid();

  /// Get all logs
  List<SkinLog> getAllLogs() {
    return _hiveService.skinLogsBox.values.toList()
      ..sort((a, b) => b.date.compareTo(a.date));
  }

  /// Get log by ID
  SkinLog? getLogById(String id) {
    return _hiveService.skinLogsBox.get(id);
  }

  /// Get logs for a specific date
  List<SkinLog> getLogsForDate(DateTime date) {
    return getAllLogs().where((log) {
      return app_date_utils.DateUtils.isSameDay(log.date, date);
    }).toList();
  }

  /// Get logs in date range
  List<SkinLog> getLogsInRange(DateTime start, DateTime end) {
    return getAllLogs().where((log) {
      return log.date.isAfter(start.subtract(const Duration(days: 1))) &&
          log.date.isBefore(end.add(const Duration(days: 1)));
    }).toList();
  }

  /// Add new log
  Future<SkinLog> addLog(SkinLog log) async {
    final newLog = log.copyWith(id: _uuid.v4());
    await _hiveService.skinLogsBox.put(newLog.id, newLog);
    return newLog;
  }

  /// Update existing log
  Future<void> updateLog(SkinLog log) async {
    await _hiveService.skinLogsBox.put(log.id, log);
  }

  /// Delete log
  Future<void> deleteLog(String id) async {
    await _hiveService.skinLogsBox.delete(id);
  }

  /// Get log count
  int getLogCount() {
    return _hiveService.skinLogsBox.length;
  }

  /// Get average rating
  double getAverageRating() {
    final logsWithRating = getAllLogs().where((log) => log.rating != null).toList();
    if (logsWithRating.isEmpty) return 0.0;
    
    final total = logsWithRating.map((log) => log.rating!).reduce((a, b) => a + b);
    return total / logsWithRating.length;
  }

  /// Get most common conditions
  Map<String, int> getConditionFrequency() {
    final frequency = <String, int>{};
    
    for (var log in getAllLogs()) {
      for (var condition in log.conditions) {
        frequency[condition] = (frequency[condition] ?? 0) + 1;
      }
    }
    
    return frequency;
  }
}