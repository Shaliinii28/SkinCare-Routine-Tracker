import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive/hive.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/services/notification_service.dart';
import '../../../data/repositories/routine_repository.dart';
import '../../../data/repositories/product_repository.dart';
import '../../../data/repositories/skin_log_repository.dart';
import '../../../shared/providers/theme_provider.dart';

/// Profile screen with stats, settings, and theme toggle
class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  final RoutineRepository _routineRepo = RoutineRepository();
  final ProductRepository _productRepo = ProductRepository();
  final SkinLogRepository _logRepo = SkinLogRepository();
  final NotificationService _notificationService = NotificationService();
  
  bool _notificationsEnabled = false;
  String _morningTime = '07:00';
  String _nightTime = '21:00';

  @override
  void initState() {
    super.initState();
    _loadNotificationSettings();
  }

  Future<void> _editUserProfile() async {
    final box = Hive.box(AppConstants.settingsBox);
    final currentName = box.get('userName', defaultValue: '') as String;
    final currentGender = box.get('userGender', defaultValue: 'Prefer not to say') as String;
    
    final nameController = TextEditingController(text: currentName);
    String selectedGender = currentGender;
    
    final result = await showDialog<Map<String, String>>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Edit Profile'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameController,
                decoration: const InputDecoration(
                  labelText: 'Name',
                  prefixIcon: Icon(Icons.person_outline_rounded),
                ),
                textCapitalization: TextCapitalization.words,
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                value: selectedGender,
                decoration: const InputDecoration(
                  labelText: 'Gender',
                  prefixIcon: Icon(Icons.wc_rounded),
                ),
                items: const [
                  DropdownMenuItem(value: 'Male', child: Text('Male')),
                  DropdownMenuItem(value: 'Female', child: Text('Female')),
                  DropdownMenuItem(value: 'Non-binary', child: Text('Non-binary')),
                  DropdownMenuItem(value: 'Prefer not to say', child: Text('Prefer not to say')),
                ],
                onChanged: (value) {
                  setDialogState(() {
                    selectedGender = value!;
                  });
                },
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context, {
                  'name': nameController.text.trim(),
                  'gender': selectedGender,
                });
              },
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
    
    if (result != null) {
      await box.put('userName', result['name']!);
      await box.put('userGender', result['gender']!);
      setState(() {}); // Refresh UI
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Profile updated!'),
            backgroundColor: AppColors.success,
          ),
        );
      }
    }
    
    nameController.dispose();
  }

  void _showStreakHistory() {
    final allRoutines = _routineRepo.getAllRoutines();
    final routinesByDate = <String, List<dynamic>>{};
    
    // Group COMPLETED routines by date
    for (var routine in allRoutines) {
      // Only show if routine is actually completed
      if (routine.isCompleted && routine.completedAt != null) {
        final dateKey = '${routine.completedAt!.year}-${routine.completedAt!.month.toString().padLeft(2, '0')}-${routine.completedAt!.day.toString().padLeft(2, '0')}';
        routinesByDate[dateKey] = routinesByDate[dateKey] ?? [];
        routinesByDate[dateKey]!.add(routine);
      }
    }
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            const Icon(Icons.local_fire_department_rounded, color: AppColors.primaryPink),
            const SizedBox(width: 8),
            const Text('Streak History'),
          ],
        ),
        content: SizedBox(
          width: double.maxFinite,
          height: 400, // Constrain height to enable scrolling
          child: routinesByDate.isEmpty
              ? const Center(
                  child: Padding(
                    padding: EdgeInsets.all(20),
                    child: Text(
                      'No routines completed yet.\nStart your skincare journey today!',
                      textAlign: TextAlign.center,
                    ),
                  ),
                )
              : ListView.builder(
                  itemCount: routinesByDate.length,
                  itemBuilder: (context, index) {
                    final dates = routinesByDate.keys.toList()..sort((a, b) => b.compareTo(a));
                    final date = dates[index];
                    final routines = routinesByDate[date]!;
                    
                    return Card(
                      margin: const EdgeInsets.only(bottom: 8),
                      child: ListTile(
                        leading: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: AppColors.primaryPink.withOpacity(0.2),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.check_circle_rounded,
                            color: AppColors.primaryPink,
                            size: 20,
                          ),
                        ),
                        title: Text(
                          date,
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                        subtitle: Text('${routines.length} routine${routines.length > 1 ? "s" : ""} completed'),
                      ),
                    );
                  },
                ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  void _showCompletionHistory() {
    final allRoutines = _routineRepo.getAllRoutines();
    final completedRoutines = allRoutines.where((r) => r.isCompleted).toList();
    final completedCount = completedRoutines.length;
    final morningCount = completedRoutines.where((r) => r.period == 'morning').length;
    final nightCount = completedRoutines.where((r) => r.period == 'night').length;
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            const Icon(Icons.check_circle_rounded, color: AppColors.accentMint),
            const SizedBox(width: 8),
            const Text('Completion Stats'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildCompletionStat('Total Completions', completedCount, Icons.emoji_events_rounded, AppColors.accentMint),
            const SizedBox(height: 12),
            _buildCompletionStat('Morning Routines', morningCount, Icons.wb_sunny_rounded, AppColors.lemonYellow),
            const SizedBox(height: 12),
            _buildCompletionStat('Night Routines', nightCount, Icons.nightlight_round, AppColors.secondaryLavender),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  void _showAllAchievements(int streak, int products, int logs) {
    final achievements = [
      {'title': 'First Routine', 'icon': Icons.star_rounded, 'color': AppColors.lemonYellow, 'unlocked': streak >= 1, 'requirement': '1 day streak'},
      {'title': 'Week Warrior', 'icon': Icons.local_fire_department_rounded, 'color': AppColors.primaryPink, 'unlocked': streak >= 7, 'requirement': '7 day streak', 'progress': streak},
      {'title': 'Month Master', 'icon': Icons.workspace_premium_rounded, 'color': AppColors.accentMint, 'unlocked': streak >= 30, 'requirement': '30 day streak', 'progress': streak},
      {'title': 'Product Collector', 'icon': Icons.inventory_2_rounded, 'color': AppColors.secondaryLavender, 'unlocked': products >= 10, 'requirement': '10 products', 'progress': products},
      {'title': 'Dedicated Tracker', 'icon': Icons.fact_check_rounded, 'color': AppColors.skyBlue, 'unlocked': logs >= 10, 'requirement': '10 skin logs', 'progress': logs},
      {'title': 'Consistency King', 'icon': Icons.emoji_events_rounded, 'color': AppColors.primaryPink, 'unlocked': streak >= 50, 'requirement': '50 day streak', 'progress': streak},
      {'title': 'Skincare Expert', 'icon': Icons.local_fire_department_rounded, 'color': AppColors.lemonYellow, 'unlocked': streak >= 100, 'requirement': '100 day streak', 'progress': streak},
    ];
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            const Icon(Icons.emoji_events_rounded, color: AppColors.primaryPink),
            const SizedBox(width: 8),
            const Text('All Achievements'),
          ],
        ),
        content: SizedBox(
          width: double.maxFinite,
          child: ListView.builder(
            shrinkWrap: true,
            itemCount: achievements.length,
            itemBuilder: (context, index) {
              final achievement = achievements[index];
              final unlocked = achievement['unlocked'] as bool;
              final progress = achievement['progress'] as int? ?? 0;
              
              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                color: unlocked
                    ? (achievement['color'] as Color).withOpacity(0.1)
                    : Colors.grey.withOpacity(0.1),
                child: ListTile(
                  leading: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: unlocked
                          ? (achievement['color'] as Color).withOpacity(0.2)
                          : Colors.grey.withOpacity(0.2),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      achievement['icon'] as IconData,
                      color: unlocked ? achievement['color'] as Color : Colors.grey,
                      size: 24,
                    ),
                  ),
                  title: Text(
                    achievement['title'] as String,
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: unlocked ? null : Colors.grey,
                    ),
                  ),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(achievement['requirement'] as String),
                      if (!unlocked && progress > 0)
                        Padding(
                          padding: const EdgeInsets.only(top: 4),
                          child: LinearProgressIndicator(
                            value: progress / int.parse((achievement['requirement'] as String).split(' ')[0]),
                            backgroundColor: Colors.grey[300],
                            valueColor: AlwaysStoppedAnimation(achievement['color'] as Color),
                          ),
                        ),
                    ],
                  ),
                  trailing: unlocked
                      ? const Icon(Icons.check_circle, color: AppColors.success)
                      : Icon(Icons.lock_outline, color: Colors.grey[400]),
                ),
              );
            },
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  Widget _buildCompletionStat(String label, int count, IconData icon, Color color) {
    // Use darker colors for better visibility in light mode
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final displayColor = isDark ? color : _darkenColor(color);
    
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: displayColor.withOpacity(isDark ? 0.2 : 0.15),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: displayColor.withOpacity(0.5), width: 1.5),
      ),
      child: Row(
        children: [
          Icon(icon, color: displayColor, size: 32),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                    color: displayColor,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  count.toString(),
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: displayColor,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
  
  // Helper method to darken colors for light mode
  Color _darkenColor(Color color) {
    final hsl = HSLColor.fromColor(color);
    return hsl.withLightness((hsl.lightness - 0.2).clamp(0.0, 1.0)).toColor();
  }

  Future<void> _loadNotificationSettings() async {
    try {
      if (!Hive.isBoxOpen(AppConstants.settingsBox)) {
        print('Settings box not open, skipping notification settings load');
        return;
      }
      
      final box = Hive.box(AppConstants.settingsBox);
      setState(() {
        _notificationsEnabled = box.get('notificationsEnabled', defaultValue: false) as bool;
        _morningTime = box.get('morningReminderTime', defaultValue: '07:00') as String;
        _nightTime = box.get('nightReminderTime', defaultValue: '21:00') as String;
      });
      print('Notification settings loaded');
    } catch (e) {
      print('Error loading notification settings: $e');
    }
  }

  Future<void> _toggleNotifications(bool value) async {
    print('Toggle notifications: $value');
    
    try {
      if (value) {
        // Request permission first
        final granted = await _notificationService.requestPermission();
        print('Permission granted: $granted');
        
        if (!granted) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Please enable notifications in Settings → Apps → Skincare Routine Tracker → Notifications'),
                backgroundColor: Colors.orange,
                duration: Duration(seconds: 4),
              ),
            );
          }
          return;
        }
      }

      // Save setting - Check if box is open
      if (!Hive.isBoxOpen(AppConstants.settingsBox)) {
        print('Settings box not open, cannot save');
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Error: Settings storage not ready'),
              backgroundColor: Colors.red,
            ),
          );
        }
        return;
      }
      
      final box = Hive.box(AppConstants.settingsBox);
      await box.put('notificationsEnabled', value);
      print('Saved notification setting: $value');
      
      setState(() {
        _notificationsEnabled = value;
      });

      // Setup or cancel reminders
      if (value) {
        await _notificationService.setupRoutineReminders();
        print('Reminders scheduled');
      } else {
        await _notificationService.cancelAllNotifications();
        print('Reminders cancelled');
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              value 
                  ? 'Notifications enabled! You\'ll receive cute reminders 🔔' 
                  : 'Notifications disabled',
            ),
            backgroundColor: AppColors.success,
            duration: const Duration(seconds: 2),
          ),
        );
      }
    } catch (e) {
      print('Error toggling notifications: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }
   

  Future<void> _updateReminderTime(String type) async {
    try {
      final initialTime = type == 'morning' ? _morningTime : _nightTime;
      final parts = initialTime.split(':');
      
      final selectedTime = await showTimePicker(
        context: context,
        initialTime: TimeOfDay(
          hour: int.parse(parts[0]),
          minute: int.parse(parts[1]),
        ),
      );

      if (selectedTime != null) {
        final timeString = '${selectedTime.hour.toString().padLeft(2, '0')}:${selectedTime.minute.toString().padLeft(2, '0')}';
        
        if (!Hive.isBoxOpen(AppConstants.settingsBox)) {
          print('Settings box not open');
          return;
        }
        
        final box = Hive.box(AppConstants.settingsBox);
        if (type == 'morning') {
          await box.put('morningReminderTime', timeString);
          setState(() => _morningTime = timeString);
        } else {
          await box.put('nightReminderTime', timeString);
          setState(() => _nightTime = timeString);
        }

        // Update reminders
        if (_notificationsEnabled) {
          await _notificationService.setupRoutineReminders();
        }

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Reminder time updated!'),
              backgroundColor: AppColors.success,
            ),
          );
        }
      }
    } catch (e) {
      print('Error updating reminder time: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final streak = _routineRepo.calculateStreak();
    final productCount = _productRepo.getProductCount();
    final logCount = _logRepo.getLogCount();
    final completedRoutines = _routineRepo.getCompletedCount();
    final themeMode = ref.watch(themeProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.profile),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            // Avatar Section
            _buildAvatarSection(),
            const SizedBox(height: 32),

            // Stats Grid
            GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 1.0, // Increased from 1.3 to make cards shorter
              children: [
                _buildStatCard(
                  'Streak',
                  '$streak days',
                  AppColors.primaryPink,
                  Icons.local_fire_department_rounded,
                ),
                _buildStatCard(
                  'Completed',
                  '$completedRoutines',
                  AppColors.accentMint,
                  Icons.check_circle_rounded,
                ),
                _buildStatCard(
                  'Products',
                  '$productCount',
                  AppColors.secondaryLavender,
                  Icons.shopping_bag_rounded,
                ),
                _buildStatCard(
                  'Logs',
                  '$logCount',
                  AppColors.skyBlue,
                  Icons.auto_stories_rounded,
                ),
              ],
            ),
            const SizedBox(height: 32),

            // Theme Settings Section
            _buildSectionHeader('Appearance'),
            const SizedBox(height: 16),
            _buildThemeCard(themeMode, isDark),
            const SizedBox(height: 32),

            // Notifications Section
            _buildSectionHeader('Notifications'),
            const SizedBox(height: 16),
            _buildNotificationsCard(),
            const SizedBox(height: 32),

            // Achievements Section
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    'Achievements',
                    style: Theme.of(context).textTheme.displaySmall,
                  ),
                ),
                TextButton.icon(
                  onPressed: () => _showAllAchievements(streak, productCount, logCount),
                  icon: const Icon(Icons.emoji_events_rounded, size: 18),
                  label: const Text('View All'),
                  style: TextButton.styleFrom(
                    foregroundColor: AppColors.primaryPink,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            _buildAchievementsPreview(streak, productCount, logCount),
            const SizedBox(height: 32),

            // Privacy Section
            _buildSectionHeader('Privacy & Data'),
            const SizedBox(height: 16),
            _buildPrivacyCard(),
            const SizedBox(height: 32),

            // About Section
            _buildSectionHeader('About'),
            const SizedBox(height: 16),
            _buildAboutCard(),
          ],
        ),
      ),
    );
  }

  Widget _buildAvatarSection() {
    // Get user name and gender
    String userName = 'Skincare Enthusiast';
    String userGender = 'Prefer not to say';
    
    try {
      if (Hive.isBoxOpen(AppConstants.settingsBox)) {
        final box = Hive.box(AppConstants.settingsBox);
        final name = box.get('userName', defaultValue: '');
        if (name is String && name.isNotEmpty) {
          userName = name;
        }
        userGender = box.get('userGender', defaultValue: 'Prefer not to say') as String;
      }
    } catch (e) {
      userName = 'Skincare Enthusiast';
    }
    
    // Choose icon based on gender
    IconData avatarIcon;
    if (userGender == 'Male') {
      avatarIcon = Icons.face_rounded;
    } else if (userGender == 'Female') {
      avatarIcon = Icons.face_3_rounded;
    } else {
      avatarIcon = Icons.person_rounded;
    }
    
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
      child: Column(
        children: [
          Stack(
            children: [
              Container(
                width: 100,
                height: 100,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.3),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  avatarIcon,
                  size: 60,
                  color: Colors.white,
                ),
              ),
              Positioned(
                right: 0,
                bottom: 0,
                child: GestureDetector(
                  onTap: _editUserProfile,
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.edit_rounded,
                      size: 16,
                      color: AppColors.primaryPink,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            userName,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            AppStrings.appTagline,
            style: TextStyle(
              color: Colors.white.withOpacity(0.9),
              fontSize: 14,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard(String label, String value, Color color, IconData icon) {
    // Determine action based on label
    VoidCallback? onTap;
    
    if (label == 'Streak') {
      onTap = () => _showStreakHistory();
    } else if (label == 'Completed') {
      onTap = () => _showCompletionHistory();
    }
    // Note: Products and Logs navigation handled by bottom nav bar
    
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16), // Reduced from 16
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(16), // Reduced from 16
          boxShadow: [
            BoxShadow(
              color: AppColors.shadowLight,
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            // Icon
            Container(
              padding: const EdgeInsets.all(10), // Reduced from 10
              decoration: BoxDecoration(
                color: color.withOpacity(0.15),
                shape: BoxShape.circle,
              ),
              child: Icon(
                icon,
                size: 28, // Reduced from 28
                color: color,
              ),
            ),
            const SizedBox(height: 10), // Reduced from 10
            // Label
            Text(
              label,
              style: TextStyle(
                fontSize: 13, // Reduced from 13
                color: color,
                fontWeight: FontWeight.w600,
              ),
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 2),
            // Value
            Text(
              value,
              style: TextStyle(
                fontSize: 22, // Reduced from 22
                fontWeight: FontWeight.bold,
                color: color,
              ),
              maxLines: 1,
              overflow: TextOverflow.fade,
            ),
            if (onTap != null) ...[
              const SizedBox(height: 2),
              Icon(
                Icons.touch_app_rounded,
                size: 12, // Reduced from 12
                color: color.withOpacity(0.5),
              ),
            ],
          ],
        ),
      ),
    );
  }


  Widget _buildSectionHeader(String title) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Text(
        title,
        style: Theme.of(context).textTheme.displaySmall,
      ),
    );
  }

  Widget _buildThemeCard(ThemeMode themeMode, bool isDark) {
    String getThemeLabel() {
      switch (themeMode) {
        case ThemeMode.light:
          return 'Light Mode';
        case ThemeMode.dark:
          return 'Dark Mode';
        case ThemeMode.system:
          return 'System Default (${isDark ? "Dark" : "Light"})';
      }
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            // Theme Toggle Row
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.primaryPink.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    isDark ? Icons.dark_mode_rounded : Icons.light_mode_rounded,
                    color: AppColors.primaryPink,
                    size: 28,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Theme',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        getThemeLabel(),
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            
            // Theme Options
            _buildThemeOption(
              'System Default',
              'Match device theme',
              Icons.settings_rounded,
              themeMode == ThemeMode.system,
              () => ref.read(themeProvider.notifier).useSystemTheme(),
            ),
            const SizedBox(height: 12),
            _buildThemeOption(
              'Light Mode',
              'Always use light theme',
              Icons.light_mode_rounded,
              themeMode == ThemeMode.light,
              () => ref.read(themeProvider.notifier).setTheme(ThemeMode.light),
            ),
            const SizedBox(height: 12),
            _buildThemeOption(
              'Dark Mode',
              'Always use dark theme',
              Icons.dark_mode_rounded,
              themeMode == ThemeMode.dark,
              () => ref.read(themeProvider.notifier).setTheme(ThemeMode.dark),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildThemeOption(
    String title,
    String subtitle,
    IconData icon,
    bool isSelected,
    VoidCallback onTap,
  ) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isSelected
              ? AppColors.primaryPink.withOpacity(0.1)
              : Colors.transparent,
          border: Border.all(
            color: isSelected
                ? AppColors.primaryPink
                : AppColors.textHint.withOpacity(0.3),
            width: isSelected ? 2 : 1,
          ),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Icon(
              icon,
              color: isSelected ? AppColors.primaryPink : AppColors.textSecondary,
              size: 24,
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                      color: isSelected ? AppColors.primaryPink : null,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ),
            if (isSelected)
              const Icon(
                Icons.check_circle_rounded,
                color: AppColors.primaryPink,
                size: 24,
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildAchievementsPreview(int streak, int products, int logs) {
    final achievements = [
      if (streak >= 1)
        _buildAchievementBadge(Icons.star_rounded, 'First Routine', true, AppColors.lemonYellow),
      if (streak >= 7)
        _buildAchievementBadge(Icons.local_fire_department_rounded, 'Week Warrior', true, AppColors.primaryPink),
      if (streak >= 30)
        _buildAchievementBadge(Icons.workspace_premium_rounded, 'Month Master', true, AppColors.accentMint),
      if (products >= 10)
        _buildAchievementBadge(Icons.inventory_2_rounded, 'Product Collector', true, AppColors.secondaryLavender),
      if (logs >= 10)
        _buildAchievementBadge(Icons.fact_check_rounded, 'Dedicated Tracker', true, AppColors.skyBlue),
    ];

    if (achievements.isEmpty) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              const Icon(Icons.emoji_events_outlined, size: 48, color: AppColors.textHint),
              const SizedBox(height: 12),
              Text(
                'Complete routines to unlock achievements!',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ],
          ),
        ),
      );
    }

    return Wrap(
      spacing: 12,
      runSpacing: 12,
      children: achievements,
    );
  }

  Widget _buildAchievementBadge(IconData icon, String title, bool unlocked, Color iconColor) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: unlocked
            ? AppColors.primaryPink.withOpacity(0.1)
            : AppColors.textHint.withOpacity(0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: unlocked ? AppColors.primaryPink : AppColors.textHint,
          width: 1.5,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: 22,
            color: unlocked ? iconColor : AppColors.textHint,
          ),
          const SizedBox(width: 8),
          Text(
            title,
            style: TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: 13,
              color: unlocked ? AppColors.primaryPink : AppColors.textHint,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNotificationsCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.accentMint.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    _notificationsEnabled ? Icons.notifications_active_rounded : Icons.notifications_off_rounded,
                    color: AppColors.accentMint,
                    size: 28,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Routine Reminders',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        _notificationsEnabled ? 'Enabled' : 'Disabled',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    ],
                  ),
                ),
                Switch(
                  value: _notificationsEnabled,
                  onChanged: _toggleNotifications,
                  activeColor: AppColors.accentMint,
                ),
              ],
            ),
            
            if (_notificationsEnabled) ...[
              const SizedBox(height: 16),
              const Divider(),
              const SizedBox(height: 16),
              
              // Morning reminder
              InkWell(
                onTap: () => _updateReminderTime('morning'),
                borderRadius: BorderRadius.circular(12),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  child: Row(
                    children: [
                      const Icon(Icons.wb_sunny_rounded, color: AppColors.lemonYellow),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'Morning Reminder',
                          style: Theme.of(context).textTheme.bodyLarge,
                        ),
                      ),
                      Text(
                        _morningTime,
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          color: AppColors.primaryPink,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(width: 8),
                      const Icon(Icons.chevron_right_rounded, color: AppColors.textHint),
                    ],
                  ),
                ),
              ),
              
              // Night reminder
              InkWell(
                onTap: () => _updateReminderTime('night'),
                borderRadius: BorderRadius.circular(12),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  child: Row(
                    children: [
                      const Icon(Icons.nightlight_round, color: AppColors.secondaryLavender),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'Night Reminder',
                          style: Theme.of(context).textTheme.bodyLarge,
                        ),
                      ),
                      Text(
                        _nightTime,
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          color: AppColors.primaryPink,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(width: 8),
                      const Icon(Icons.chevron_right_rounded, color: AppColors.textHint),
                    ],
                  ),
                ),
              ),
              
              const SizedBox(height: 12),
              const Divider(),
              const SizedBox(height: 12),
              
              Row(
                children: [
                  Icon(
                    Icons.info_outline_rounded,
                    size: 20,
                    color: Theme.of(context).textTheme.bodyMedium?.color,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Get cute reminders to stay consistent with your routine!',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildPrivacyCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppColors.success.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.lock_rounded,
                    color: AppColors.success,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Your Data is Safe',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              AppStrings.privacyStatement,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 16),
            const Divider(),
            const SizedBox(height: 12),
            _buildPrivacyFeature(Icons.phone_android_rounded, 'Local Storage Only'),
            _buildPrivacyFeature(Icons.lock_outline_rounded, 'Encrypted Data'),
            _buildPrivacyFeature(Icons.block_rounded, 'No Tracking'),
            _buildPrivacyFeature(Icons.wifi_off_rounded, 'Offline First'),
          ],
        ),
      ),
    );
  }

  Widget _buildPrivacyFeature(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Icon(icon, size: 20, color: AppColors.success),
          const SizedBox(width: 12),
          Text(text, style: const TextStyle(fontSize: 14)),
        ],
      ),
    );
  }

  Widget _buildAboutCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              AppStrings.appName,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            Text(
              'Version 1.0.0',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 16),
            Text(
              AppStrings.appTagline,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 16),
            const Divider(),
            const SizedBox(height: 16),
            Text(
              '© 2026 OneKindSB. All rights reserved.',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }
}