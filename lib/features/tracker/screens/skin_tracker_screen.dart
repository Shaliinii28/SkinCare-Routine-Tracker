import 'dart:io';
import 'package:flutter/material.dart';
import 'package:table_calendar/table_calendar.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/utils/date_utils.dart' as app_date_utils;
import '../../../data/models/skin_log.dart';
import '../../../data/repositories/skin_log_repository.dart';
import 'add_log_screen.dart';
import 'edit_log_screen.dart';
import 'photo_viewer_screen.dart';

/// Skin tracker screen with calendar, logs, and edit/delete options
class SkinTrackerScreen extends StatefulWidget {
  const SkinTrackerScreen({super.key});

  @override
  State<SkinTrackerScreen> createState() => _SkinTrackerScreenState();
}

class _SkinTrackerScreenState extends State<SkinTrackerScreen> {
  final SkinLogRepository _logRepo = SkinLogRepository();
  DateTime _focusedDay = DateTime.now();
  DateTime _selectedDay = DateTime.now();
  List<SkinLog> _logs = [];

  @override
  void initState() {
    super.initState();
    _loadLogs();
  }

  void _loadLogs() {
    setState(() {
      _logs = _logRepo.getAllLogs();
    });
  }

  List<SkinLog> _getLogsForDay(DateTime day) {
    return _logs.where((log) => app_date_utils.DateUtils.isSameDay(log.date, day)).toList();
  }

  Future<void> _deleteLog(SkinLog log) async {
    // Show confirmation dialog
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Delete Log'),
        content: const Text('Are you sure you want to delete this skin log? This action cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      // Delete photos from storage
      for (var photoPath in log.photoPaths) {
        try {
          final file = File(photoPath);
          if (await file.exists()) {
            await file.delete();
          }
        } catch (e) {
          // Ignore photo deletion errors
        }
      }

      // Delete log from database
      await _logRepo.deleteLog(log.id);
      _loadLogs();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Log deleted successfully'),
            backgroundColor: AppColors.success,
          ),
        );
      }
    }
  }

  void _showLogOptions(SkinLog log) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.textHint,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 20),
              ListTile(
                leading: const Icon(Icons.edit_rounded, color: AppColors.primaryPink),
                title: const Text('Edit Log'),
                onTap: () {
                  Navigator.pop(context);
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => EditLogScreen(log: log),
                    ),
                  ).then((_) => _loadLogs());
                },
              ),
              ListTile(
                leading: const Icon(Icons.delete_rounded, color: Colors.red),
                title: const Text('Delete Log', style: TextStyle(color: Colors.red)),
                onTap: () {
                  Navigator.pop(context);
                  _deleteLog(log);
                },
              ),
              const SizedBox(height: 8),
              OutlinedButton(
                onPressed: () => Navigator.pop(context),
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(double.infinity, 48),
                ),
                child: const Text('Cancel'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.skinTracker),
      ),
      body: Column(
        children: [
          // Calendar - Use Flexible to allow it to shrink if needed
          Flexible(
            flex: 0,
            child: Card(
              margin: const EdgeInsets.all(16),
              child: TableCalendar(
                firstDay: DateTime.now().subtract(const Duration(days: 365)),
                lastDay: DateTime.now(),
                focusedDay: _focusedDay,
                selectedDayPredicate: (day) => app_date_utils.DateUtils.isSameDay(_selectedDay, day),
                onDaySelected: (selectedDay, focusedDay) {
                  setState(() {
                    _selectedDay = selectedDay;
                    _focusedDay = focusedDay;
                  });
                },
                calendarStyle: CalendarStyle(
                  todayDecoration: BoxDecoration(
                    color: AppColors.primaryPink.withOpacity(0.3),
                    shape: BoxShape.circle,
                  ),
                  selectedDecoration: const BoxDecoration(
                    color: AppColors.primaryPink,
                    shape: BoxShape.circle,
                  ),
                  markerDecoration: const BoxDecoration(
                    color: AppColors.accentMint,
                    shape: BoxShape.circle,
                  ),
                ),
                headerStyle: const HeaderStyle(
                  formatButtonVisible: false,
                  titleCentered: true,
                ),
                eventLoader: _getLogsForDay,
              ),
            ),
          ),

          // Logs List
          Expanded(
            child: _logs.isEmpty
                ? _buildEmptyState()
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: _logs.length,
                    itemBuilder: (context, index) {
                      return _buildLogCard(_logs[index]);
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const AddLogScreen()),
          );
          _loadLogs();
        },
        icon: const Icon(Icons.add_rounded),
        label: const Text(AppStrings.addLog),
        backgroundColor: AppColors.primaryPink,
        foregroundColor: Colors.white,
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.face_outlined,
              size: 80,
              color: AppColors.textHint,
            ),
            const SizedBox(height: 16),
            Text(
              'No skin logs yet',
              style: Theme.of(context).textTheme.displaySmall,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              'Start tracking your skin journey',
              style: Theme.of(context).textTheme.bodyMedium,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLogCard(SkinLog log) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: () => _showLogOptions(log),
        onLongPress: () => _showLogOptions(log),
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header with date, mood, and menu
              Row(
                children: [
                  Expanded(
                    child: Row(
                      children: [
                        Text(
                          app_date_utils.DateUtils.formatDate(log.date),
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 16,
                          ),
                        ),
                        const SizedBox(width: 8),
                        _getMoodIcon(log.mood),
                      ],
                    ),
                  ),
                  if (log.rating != null)
                    Row(
                      children: List.generate(5, (index) {
                        return Icon(
                          index < log.rating! ? Icons.star : Icons.star_border,
                          size: 16,
                          color: AppColors.lemonYellow,
                        );
                      }),
                    ),
                  const SizedBox(width: 8),
                  IconButton(
                    icon: const Icon(Icons.more_vert_rounded),
                    onPressed: () => _showLogOptions(log),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                  ),
                ],
              ),

              // Photos
              if (log.photoPaths.isNotEmpty) ...[
                const SizedBox(height: 12),
                SizedBox(
                  height: 80,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: log.photoPaths.length,
                    itemBuilder: (context, index) {
                      return GestureDetector(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => PhotoViewerScreen(
                                photoPath: log.photoPaths[index],
                                date: app_date_utils.DateUtils.formatDate(log.date),
                              ),
                            ),
                          );
                        },
                        child: Container(
                          width: 80,
                          margin: const EdgeInsets.only(right: 8),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(12),
                            image: DecorationImage(
                              image: FileImage(File(log.photoPaths[index])),
                              fit: BoxFit.cover,
                            ),
                          ),
                          child: Container(
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(12),
                              gradient: LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: [
                                  Colors.transparent,
                                  Colors.black.withOpacity(0.3),
                                ],
                              ),
                            ),
                            child: const Align(
                              alignment: Alignment.bottomRight,
                              child: Padding(
                                padding: EdgeInsets.all(4),
                                child: Icon(
                                  Icons.zoom_in_rounded,
                                  color: Colors.white,
                                  size: 16,
                                ),
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],

              // Conditions
              if (log.conditions.isNotEmpty) ...[
                const SizedBox(height: 12),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: log.conditions.map((condition) {
                    return _buildConditionChip(condition);
                  }).toList(),
                ),
              ],

              // Season
              if (log.season != null) ...[
                const SizedBox(height: 8),
                Row(
                  children: [
                    Icon(
                      _getSeasonIcon(log.season!),
                      size: 16,
                      color: AppColors.textSecondary,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      log.season![0].toUpperCase() + log.season!.substring(1),
                      style: TextStyle(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ],

              // Lifestyle factors
              if (log.lifestyleFactors.isNotEmpty) ...[
                const SizedBox(height: 8),
                Wrap(
                  spacing: 4,
                  runSpacing: 4,
                  children: log.lifestyleFactors.map((factor) {
                    return Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: AppColors.secondaryLavender.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        factor,
                        style: const TextStyle(
                          fontSize: 11,
                          color: AppColors.secondaryLavender,
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ],

              // Notes
              if (log.notes.isNotEmpty) ...[
                const SizedBox(height: 12),
                Text(
                  log.notes,
                  style: Theme.of(context).textTheme.bodyMedium,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _getMoodIcon(String mood) {
    switch (mood) {
      case 'happy':
        return const Text('😊', style: TextStyle(fontSize: 24));
      case 'neutral':
        return const Text('😐', style: TextStyle(fontSize: 24));
      case 'sad':
        return const Text('😔', style: TextStyle(fontSize: 24));
      default:
        return const SizedBox();
    }
  }

  IconData _getSeasonIcon(String season) {
    switch (season.toLowerCase()) {
      case 'spring':
        return Icons.local_florist_rounded;
      case 'summer':
        return Icons.wb_sunny_rounded;
      case 'fall':
        return Icons.park_rounded;
      case 'winter':
        return Icons.ac_unit_rounded;
      default:
        return Icons.calendar_today_rounded;
    }
  }

  Widget _buildConditionChip(String condition) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: _getConditionColor(condition).withOpacity(0.2),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        condition,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: _getConditionColor(condition),
        ),
      ),
    );
  }

  Color _getConditionColor(String condition) {
    switch (condition.toLowerCase()) {
      case 'clear':
        return AppColors.conditionClear;
      case 'acne':
        return AppColors.conditionAcne;
      case 'dry':
        return AppColors.conditionDry;
      case 'oily':
        return AppColors.conditionOily;
      case 'sensitive':
        return AppColors.conditionSensitive;
      case 'redness':
        return AppColors.conditionRed;
      case 'glowing':
        return AppColors.conditionGlow;
      case 'textured':
        return AppColors.conditionTexture;
      default:
        return AppColors.textSecondary;
    }
  }
}