import 'package:uuid/uuid.dart';
import '../models/routine.dart';
import '../local/hive_service.dart';
import '../../core/utils/date_utils.dart' as app_date_utils;

/// Repository for managing routines
class RoutineRepository {
  final HiveService _hiveService = HiveService();
  final Uuid _uuid = const Uuid();

  /// Get all routines
  List<Routine> getAllRoutines() {
    return _hiveService.routinesBox.values.toList();
  }

  /// Get routine by ID
  Routine? getRoutineById(String id) {
    return _hiveService.routinesBox.get(id);
  }

  /// Get today's routines
  List<Routine> getTodayRoutines() {
    final today = DateTime.now();
    return getAllRoutines().where((r) {
      return app_date_utils.DateUtils.isSameDay(r.date, today);
    }).toList();
  }

  /// Get routine for specific date and period
  Routine? getRoutine(DateTime date, String period) {
    return getAllRoutines().firstWhere(
      (r) => app_date_utils.DateUtils.isSameDay(r.date, date) && r.period == period,
      orElse: () => Routine(
        id: '',
        date: date,
        period: period,
        productIds: [],
      ),
    );
  }

  /// Create or get routine for date and period
  Future<Routine> getOrCreateRoutine(DateTime date, String period) async {
    final existing = getAllRoutines().where((r) {
      return app_date_utils.DateUtils.isSameDay(r.date, date) && r.period == period;
    }).firstOrNull;

    if (existing != null) {
      return existing;
    }

    // Create new routine with empty product list
    // Products will be added separately
    final newRoutine = Routine(
      id: _uuid.v4(),
      date: date,
      period: period,
      productIds: [],
    );

    await _hiveService.routinesBox.put(newRoutine.id, newRoutine);
    return newRoutine;
  }
  
  /// Add product to routine
  Future<void> addProductToRoutine(String routineId, String productId) async {
    final routine = getRoutineById(routineId);
    if (routine == null) return;
    
    if (!routine.productIds.contains(productId)) {
      final updatedProductIds = List<String>.from(routine.productIds)..add(productId);
      final updated = routine.copyWith(productIds: updatedProductIds);
      await updateRoutine(updated);
    }
  }
  
  /// Remove product from routine
  Future<void> removeProductFromRoutine(String routineId, String productId) async {
    final routine = getRoutineById(routineId);
    if (routine == null) return;
    
    final updatedProductIds = List<String>.from(routine.productIds)..remove(productId);
    final updatedCompletedIds = List<String>.from(routine.completedProductIds)..remove(productId);
    
    final updated = routine.copyWith(
      productIds: updatedProductIds,
      completedProductIds: updatedCompletedIds,
      isCompleted: updatedProductIds.isNotEmpty && 
                   updatedCompletedIds.length == updatedProductIds.length,
    );
    await updateRoutine(updated);
  }

  /// Update routine
  Future<void> updateRoutine(Routine routine) async {
    await _hiveService.routinesBox.put(routine.id, routine);
  }

  /// Mark product as completed in routine
  Future<void> toggleProductCompletion(String routineId, String productId) async {
    final routine = getRoutineById(routineId);
    if (routine == null) return;

    final completedProducts = List<String>.from(routine.completedProductIds);
    if (completedProducts.contains(productId)) {
      completedProducts.remove(productId);
    } else {
      completedProducts.add(productId);
    }

    final updated = routine.copyWith(
      completedProductIds: completedProducts,
      isCompleted: completedProducts.length == routine.productIds.length,
      completedAt: completedProducts.length == routine.productIds.length
          ? DateTime.now()
          : null,
    );

    await updateRoutine(updated);
  }

  /// Complete entire routine
  Future<void> completeRoutine(String routineId) async {
    final routine = getRoutineById(routineId);
    if (routine == null) return;

    final updated = routine.copyWith(
      completedProductIds: routine.productIds,
      isCompleted: true,
      completedAt: DateTime.now(),
    );

    await updateRoutine(updated);
  }

  /// Calculate current streak
  int calculateStreak() {
    final routines = getAllRoutines()
      ..sort((a, b) => b.date.compareTo(a.date));

    int streak = 0;
    DateTime checkDate = app_date_utils.DateUtils.startOfDay(DateTime.now());

    // Group routines by date
    final routinesByDate = <DateTime, List<Routine>>{};
    for (var routine in routines) {
      final dateKey = app_date_utils.DateUtils.startOfDay(routine.date);
      routinesByDate.putIfAbsent(dateKey, () => []).add(routine);
    }

    // Check consecutive days
    while (true) {
      final dayRoutines = routinesByDate[checkDate];
      
      if (dayRoutines == null || dayRoutines.isEmpty) {
        break;
      }
      
      // Check if at least one routine is completed on this day
      final hasCompletedRoutine = dayRoutines.any((r) => r.isCompleted);
      
      if (hasCompletedRoutine) {
        streak++;
        checkDate = checkDate.subtract(const Duration(days: 1));
      } else {
        break;
      }
    }

    return streak;
  }

  /// Get completed routines count
  int getCompletedCount() {
    return getAllRoutines().where((r) => r.isCompleted).length;
  }

  /// Get routines in date range
  List<Routine> getRoutinesInRange(DateTime start, DateTime end) {
    return getAllRoutines().where((r) {
      return r.date.isAfter(start.subtract(const Duration(days: 1))) &&
          r.date.isBefore(end.add(const Duration(days: 1)));
    }).toList();
  }

  /// Delete routine
  Future<void> deleteRoutine(String id) async {
    await _hiveService.routinesBox.delete(id);
  }
}

extension _FirstWhereOrNullExtension<E> on Iterable<E> {
  E? get firstOrNull => isEmpty ? null : first;
}