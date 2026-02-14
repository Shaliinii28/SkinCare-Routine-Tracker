import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive/hive.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/utils/date_utils.dart' as app_date_utils;
import '../../../data/repositories/routine_repository.dart';
import '../../../data/repositories/product_repository.dart';
import '../../routine/screens/routine_screen.dart';

/// Dashboard screen - Home of the app
class DashboardScreen extends ConsumerStatefulWidget {
  const DashboardScreen({super.key});

  @override
  ConsumerState<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends ConsumerState<DashboardScreen> with WidgetsBindingObserver {
  final RoutineRepository _routineRepo = RoutineRepository();
  final ProductRepository _productRepo = ProductRepository();
  
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }
  
  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }
  
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      // Refresh when app comes back to foreground
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    final greeting = app_date_utils.DateUtils.getGreeting();
    final streak = _routineRepo.calculateStreak();
    final todayRoutines = _routineRepo.getTodayRoutines();
    final productCount = _productRepo.getProductCount();
    
    // Get user name
    String userName = 'There';
    try {
      if (Hive.isBoxOpen(AppConstants.settingsBox)) {
        final box = Hive.box(AppConstants.settingsBox);
        userName = box.get('userName', defaultValue: 'There') as String;
      }
    } catch (e) {
      userName = 'There';
    }

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Personalized Greeting
              RichText(
                text: TextSpan(
                  style: Theme.of(context).textTheme.displayMedium,
                  children: [
                    TextSpan(text: '$greeting, '),
                    TextSpan(
                      text: userName,
                      style: TextStyle(
                        color: AppColors.primaryPink,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const TextSpan(text: '! 🌞'),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              Text(
                AppStrings.appTagline,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 24),

              // Streak Card
              _buildStreakCard(streak),
              const SizedBox(height: 24),

              // Today's Routines
              Text(
                AppStrings.todayRoutine,
                style: Theme.of(context).textTheme.displaySmall,
              ),
              const SizedBox(height: 16),
              _buildRoutineCard(
                context,
                AppConstants.periodMorning,
                '☀️ ${AppStrings.morningRoutine}',
                todayRoutines.where((r) => r.period == AppConstants.periodMorning).firstOrNull,
              ),
              const SizedBox(height: 12),
              _buildRoutineCard(
                context,
                AppConstants.periodNight,
                '🌙 ${AppStrings.nightRoutine}',
                todayRoutines.where((r) => r.period == AppConstants.periodNight).firstOrNull,
              ),
              const SizedBox(height: 24),

              // Quick Stats
              Text(
                'Quick Stats',
                style: Theme.of(context).textTheme.displaySmall,
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: _buildStatCard(
                      'Products',
                      productCount.toString(),
                      Icons.shopping_bag_rounded,
                      AppColors.accentMint,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildStatCard(
                      'Completed',
                      _routineRepo.getCompletedCount().toString(),
                      Icons.check_circle_rounded,
                      AppColors.secondaryLavender,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStreakCard(int streak) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: AppColors.primaryGradient,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: AppColors.shadowMedium,
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.3),
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Icon(
              Icons.local_fire_department_rounded,
              size: 40,
              color: Colors.white,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Current Streak',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '$streak ${streak == 1 ? 'day' : 'days'}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRoutineCard(
    BuildContext context,
    String period,
    String title,
    dynamic routine,
  ) {
    final hasRoutine = routine != null;
    final hasProducts = hasRoutine && routine.productIds.isNotEmpty;
    final progress = hasRoutine ? routine.completionProgress : 0.0;
    final isCompleted = hasRoutine && routine.isCompleted;

    return Card(
      child: InkWell(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => RoutineScreen(period: period),
            ),
          ).then((_) => setState(() {}));
        },
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      title,
                      style: Theme.of(context).textTheme.displaySmall,
                    ),
                  ),
                  Icon(
                    isCompleted
                        ? Icons.check_circle_rounded
                        : Icons.circle_outlined,
                    color: isCompleted ? AppColors.success : AppColors.textHint,
                    size: 28,
                  ),
                ],
              ),
              const SizedBox(height: 12),
              if (hasProducts) ...[
                LinearProgressIndicator(
                  value: progress,
                  backgroundColor: AppColors.textHint.withOpacity(0.2),
                  valueColor: AlwaysStoppedAnimation<Color>(
                    isCompleted ? AppColors.success : AppColors.primaryPink,
                  ),
                  borderRadius: BorderRadius.circular(8),
                  minHeight: 8,
                ),
                const SizedBox(height: 8),
                Text(
                  isCompleted
                      ? AppStrings.completed
                      : '${routine.completedProductIds.length}/${routine.productIds.length} products',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ] else ...[
                Text(
                  'Add products to start your routine',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 8),
                TextButton.icon(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => RoutineScreen(period: period),
                      ),
                    ).then((_) => setState(() {}));
                  },
                  icon: const Icon(Icons.add_rounded),
                  label: const Text('Start Routine'),
                  style: TextButton.styleFrom(
                    foregroundColor: AppColors.primaryPink,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatCard(String label, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: AppColors.shadowLight,
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          Icon(icon, size: 32, color: color),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          Text(
            label,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ],
      ),
    );
  }
}

extension _FirstOrNullExtension<E> on Iterable<E> {
  E? get firstOrNull => isEmpty ? null : first;
}