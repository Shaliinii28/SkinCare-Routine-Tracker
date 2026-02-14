import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_strings.dart';
import '../../../data/models/skin_log.dart';
import '../../../data/repositories/skin_log_repository.dart';

/// Edit existing skin log screen
class EditLogScreen extends StatefulWidget {
  final SkinLog log;

  const EditLogScreen({super.key, required this.log});

  @override
  State<EditLogScreen> createState() => _EditLogScreenState();
}

class _EditLogScreenState extends State<EditLogScreen> {
  final _formKey = GlobalKey<FormState>();
  final SkinLogRepository _logRepo = SkinLogRepository();
  late TextEditingController _notesController;
  final ImagePicker _picker = ImagePicker();
  final Uuid _uuid = const Uuid();

  late String _selectedMood;
  late List<String> _selectedConditions;
  late List<String> _selectedLifestyleFactors;
  late int? _selectedRating;
  late String? _selectedSeason;
  late List<String> _photoPaths;
  bool _isSaving = false;

  final List<String> _lifestyleOptions = [
    'High Stress',
    'Diet Change',
    'New Medication',
    'More Exercise',
    'Better Sleep',
    'Good Hydration',
    'Alcohol',
    'Smoking',
  ];

  @override
  void initState() {
    super.initState();
    // Initialize with existing log data
    _notesController = TextEditingController(text: widget.log.notes);
    _selectedMood = widget.log.mood;
    _selectedConditions = List.from(widget.log.conditions);
    _selectedLifestyleFactors = List.from(widget.log.lifestyleFactors);
    _selectedRating = widget.log.rating;
    _selectedSeason = widget.log.season ?? SkinLog.getCurrentSeason();
    _photoPaths = List.from(widget.log.photoPaths);
  }

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _pickImage(ImageSource source) async {
    try {
      final XFile? image = await _picker.pickImage(
        source: source,
        maxWidth: 1200,
        imageQuality: 85,
      );

      if (image != null) {
        // Save image to app directory
        final directory = await getApplicationDocumentsDirectory();
        final photosDir = Directory('${directory.path}/skin_photos');
        if (!await photosDir.exists()) {
          await photosDir.create(recursive: true);
        }

        final fileName = '${_uuid.v4()}.jpg';
        final savedImage = await File(image.path).copy(
          '${photosDir.path}/$fileName',
        );

        setState(() {
          _photoPaths.add(savedImage.path);
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error picking image: ${e.toString()}')),
        );
      }
    }
  }

  void _showPhotoOptions() {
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
              ListTile(
                leading: const Icon(Icons.camera_alt_rounded),
                title: const Text('Take Photo'),
                onTap: () {
                  Navigator.pop(context);
                  _pickImage(ImageSource.camera);
                },
              ),
              ListTile(
                leading: const Icon(Icons.photo_library_rounded),
                title: const Text('Choose from Gallery'),
                onTap: () {
                  Navigator.pop(context);
                  _pickImage(ImageSource.gallery);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _removePhoto(int index) {
    setState(() {
      // Delete the file
      final photoPath = _photoPaths[index];
      try {
        final file = File(photoPath);
        if (file.existsSync()) {
          file.deleteSync();
        }
      } catch (e) {
        // Ignore deletion errors
      }
      _photoPaths.removeAt(index);
    });
  }

  Future<void> _saveLog() async {
    if (_isSaving) return;

    setState(() => _isSaving = true);

    try {
      final updatedLog = widget.log.copyWith(
        photoPaths: _photoPaths,
        mood: _selectedMood,
        conditions: _selectedConditions,
        rating: _selectedRating,
        notes: _notesController.text.trim(),
        season: _selectedSeason,
        lifestyleFactors: _selectedLifestyleFactors,
      );

      await _logRepo.updateLog(updatedLog);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Log updated successfully'),
            backgroundColor: AppColors.success,
          ),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error updating log: ${e.toString()}')),
        );
      }
    } finally {
      setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Edit Log'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            // Photo Section
            Text(
              'Progress Photos',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 12),
            if (_photoPaths.isEmpty)
              GestureDetector(
                onTap: _showPhotoOptions,
                child: Container(
                  height: 150,
                  decoration: BoxDecoration(
                    color: AppColors.primaryPink.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: AppColors.primaryPink.withOpacity(0.3),
                      width: 2,
                      style: BorderStyle.solid,
                    ),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.add_photo_alternate_rounded,
                        size: 48,
                        color: AppColors.primaryPink.withOpacity(0.5),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Add Photos',
                        style: TextStyle(
                          color: AppColors.primaryPink.withOpacity(0.7),
                          fontSize: 16,
                        ),
                      ),
                    ],
                  ),
                ),
              )
            else
              Column(
                children: [
                  SizedBox(
                    height: 150,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      itemCount: _photoPaths.length + 1,
                      itemBuilder: (context, index) {
                        if (index == _photoPaths.length) {
                          // Add more button
                          return GestureDetector(
                            onTap: _showPhotoOptions,
                            child: Container(
                              width: 100,
                              margin: const EdgeInsets.only(right: 12),
                              decoration: BoxDecoration(
                                color: AppColors.primaryPink.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: AppColors.primaryPink.withOpacity(0.3),
                                ),
                              ),
                              child: const Icon(
                                Icons.add_rounded,
                                size: 40,
                                color: AppColors.primaryPink,
                              ),
                            ),
                          );
                        }

                        return Stack(
                          children: [
                            Container(
                              width: 100,
                              margin: const EdgeInsets.only(right: 12),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(12),
                                image: DecorationImage(
                                  image: FileImage(File(_photoPaths[index])),
                                  fit: BoxFit.cover,
                                ),
                              ),
                            ),
                            Positioned(
                              top: 4,
                              right: 16,
                              child: GestureDetector(
                                onTap: () => _removePhoto(index),
                                child: Container(
                                  padding: const EdgeInsets.all(4),
                                  decoration: const BoxDecoration(
                                    color: Colors.black54,
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(
                                    Icons.close_rounded,
                                    color: Colors.white,
                                    size: 16,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '${_photoPaths.length} photo${_photoPaths.length != 1 ? 's' : ''} added',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            const SizedBox(height: 32),

            // Mood Selection
            Text(
              AppStrings.selectMood,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildMoodButton('happy', '😊', AppStrings.moodHappy),
                _buildMoodButton('neutral', '😐', AppStrings.moodNeutral),
                _buildMoodButton('sad', '😔', AppStrings.moodSad),
              ],
            ),
            const SizedBox(height: 32),

            // Skin Conditions
            Text(
              AppStrings.selectConditions,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: AppStrings.skinConditions.map((condition) {
                final isSelected = _selectedConditions.contains(condition);
                return FilterChip(
                  label: Text(condition),
                  selected: isSelected,
                  onSelected: (selected) {
                    setState(() {
                      if (selected) {
                        _selectedConditions.add(condition);
                      } else {
                        _selectedConditions.remove(condition);
                      }
                    });
                  },
                  backgroundColor: Theme.of(context).cardColor,
                  selectedColor: _getConditionColor(condition).withOpacity(0.3),
                  checkmarkColor: _getConditionColor(condition),
                );
              }).toList(),
            ),
            const SizedBox(height: 32),

            // Season Selection
            Text(
              'Current Season',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: ['spring', 'summer', 'fall', 'winter'].map((season) {
                final isSelected = _selectedSeason == season;
                return ChoiceChip(
                  label: Text(season[0].toUpperCase() + season.substring(1)),
                  selected: isSelected,
                  onSelected: (selected) {
                    setState(() => _selectedSeason = season);
                  },
                  backgroundColor: Theme.of(context).cardColor,
                  selectedColor: AppColors.accentMint.withOpacity(0.3),
                );
              }).toList(),
            ),
            const SizedBox(height: 32),

            // Lifestyle Factors
            Row(
              children: [
                Text(
                  'Lifestyle Factors',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(width: 8),
                Tooltip(
                  message: 'Select factors currently affecting you to track correlations with skin changes over time.',
                  child: Icon(
                    Icons.info_outline_rounded,
                    size: 20,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              'What\'s currently affecting your skin? (High stress, diet changes, etc.)',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: AppColors.textSecondary,
                fontStyle: FontStyle.italic,
              ),
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _lifestyleOptions.map((factor) {
                final isSelected = _selectedLifestyleFactors.contains(factor);
                return FilterChip(
                  label: Text(factor),
                  selected: isSelected,
                  onSelected: (selected) {
                    setState(() {
                      if (selected) {
                        _selectedLifestyleFactors.add(factor);
                      } else {
                        _selectedLifestyleFactors.remove(factor);
                      }
                    });
                  },
                  backgroundColor: Theme.of(context).cardColor,
                  selectedColor: AppColors.secondaryLavender.withOpacity(0.3),
                  checkmarkColor: AppColors.secondaryLavender,
                );
              }).toList(),
            ),
            const SizedBox(height: 32),

            // Rating
            Text(
              AppStrings.rateYourSkin,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(5, (index) {
                final rating = index + 1;
                return IconButton(
                  onPressed: () {
                    setState(() {
                      _selectedRating = rating;
                    });
                  },
                  icon: Icon(
                    _selectedRating != null && rating <= _selectedRating!
                        ? Icons.star
                        : Icons.star_border,
                    size: 40,
                    color: AppColors.lemonYellow,
                  ),
                );
              }),
            ),
            const SizedBox(height: 32),

            // Notes
            TextFormField(
              controller: _notesController,
              decoration: const InputDecoration(
                labelText: AppStrings.notes,
                hintText: 'How is your skin feeling today?',
                prefixIcon: Icon(Icons.notes_rounded),
                alignLabelWithHint: true,
              ),
              maxLines: 5,
            ),
            const SizedBox(height: 32),

            // Save Button
            ElevatedButton.icon(
              onPressed: _isSaving ? null : _saveLog,
              icon: _isSaving
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                      ),
                    )
                  : const Icon(Icons.check_rounded),
              label: Text(_isSaving ? 'Saving...' : 'Update Log'),
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(double.infinity, 56),
              ),
            ),
            const SizedBox(height: 16),

            // Cancel Button
            OutlinedButton(
              onPressed: _isSaving ? null : () => Navigator.pop(context),
              style: OutlinedButton.styleFrom(
                minimumSize: const Size(double.infinity, 56),
                side: const BorderSide(color: AppColors.textHint),
              ),
              child: const Text(AppStrings.cancel),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMoodButton(String mood, String emoji, String label) {
    final isSelected = _selectedMood == mood;
    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedMood = mood;
        });
      },
      child: Container(
        width: 100,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isSelected
              ? AppColors.primaryPink.withOpacity(0.2)
              : Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? AppColors.primaryPink : AppColors.textHint.withOpacity(0.3),
            width: 2,
          ),
        ),
        child: Column(
          children: [
            Text(emoji, style: const TextStyle(fontSize: 48)),
            const SizedBox(height: 8),
            Text(
              label,
              style: TextStyle(
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                color: isSelected ? AppColors.primaryPink : null,
              ),
            ),
          ],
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