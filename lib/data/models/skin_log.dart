import 'package:hive/hive.dart';

part 'skin_log.g.dart';

@HiveType(typeId: 3)
class SkinLog extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  DateTime date;

  @HiveField(2)
  List<String> photoPaths; // Multiple photos support

  @HiveField(3)
  String mood; // 'happy', 'neutral', 'sad'

  @HiveField(4)
  List<String> conditions;

  @HiveField(5)
  int? rating; // 1-5

  @HiveField(6)
  String notes;

  @HiveField(7)
  String? season; // 'spring', 'summer', 'fall', 'winter'

  @HiveField(8)
  List<String> lifestyleFactors; // 'stress', 'diet_change', 'new_medication', 'exercise', 'sleep', 'hydration'

  SkinLog({
    required this.id,
    required this.date,
    List<String>? photoPaths,
    required this.mood,
    required this.conditions,
    this.rating,
    this.notes = '',
    this.season,
    List<String>? lifestyleFactors,
  })  : photoPaths = photoPaths ?? [],
        lifestyleFactors = lifestyleFactors ?? [];

  SkinLog copyWith({
    String? id,
    DateTime? date,
    List<String>? photoPaths,
    String? mood,
    List<String>? conditions,
    int? rating,
    String? notes,
    String? season,
    List<String>? lifestyleFactors,
  }) {
    return SkinLog(
      id: id ?? this.id,
      date: date ?? this.date,
      photoPaths: photoPaths ?? this.photoPaths,
      mood: mood ?? this.mood,
      conditions: conditions ?? this.conditions,
      rating: rating ?? this.rating,
      notes: notes ?? this.notes,
      season: season ?? this.season,
      lifestyleFactors: lifestyleFactors ?? this.lifestyleFactors,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'date': date.toIso8601String(),
      'photoPaths': photoPaths,
      'mood': mood,
      'conditions': conditions,
      'rating': rating,
      'notes': notes,
      'season': season,
      'lifestyleFactors': lifestyleFactors,
    };
  }

  factory SkinLog.fromJson(Map<String, dynamic> json) {
    return SkinLog(
      id: json['id'] as String,
      date: DateTime.parse(json['date'] as String),
      photoPaths: json['photoPaths'] != null 
          ? List<String>.from(json['photoPaths'] as List)
          : [],
      mood: json['mood'] as String,
      conditions: List<String>.from(json['conditions'] as List),
      rating: json['rating'] as int?,
      notes: json['notes'] as String? ?? '',
      season: json['season'] as String?,
      lifestyleFactors: json['lifestyleFactors'] != null
          ? List<String>.from(json['lifestyleFactors'] as List)
          : [],
    );
  }

  /// Get current season based on date
  static String getCurrentSeason() {
    final month = DateTime.now().month;
    if (month >= 3 && month <= 5) return 'spring';
    if (month >= 6 && month <= 8) return 'summer';
    if (month >= 9 && month <= 11) return 'fall';
    return 'winter';
  }
}