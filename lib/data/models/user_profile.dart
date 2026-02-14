import 'package:hive/hive.dart';

part 'user_profile.g.dart';

@HiveType(typeId: 0)
class UserProfile extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String name;

  @HiveField(2)
  String skinType;

  @HiveField(3)
  List<String> primaryConcerns;

  @HiveField(4)
  String avatarConfig; // JSON string for avatar customization

  @HiveField(5)
  DateTime createdAt;

  UserProfile({
    required this.id,
    required this.name,
    required this.skinType,
    required this.primaryConcerns,
    required this.avatarConfig,
    required this.createdAt,
  });

  UserProfile copyWith({
    String? id,
    String? name,
    String? skinType,
    List<String>? primaryConcerns,
    String? avatarConfig,
    DateTime? createdAt,
  }) {
    return UserProfile(
      id: id ?? this.id,
      name: name ?? this.name,
      skinType: skinType ?? this.skinType,
      primaryConcerns: primaryConcerns ?? this.primaryConcerns,
      avatarConfig: avatarConfig ?? this.avatarConfig,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'skinType': skinType,
      'primaryConcerns': primaryConcerns,
      'avatarConfig': avatarConfig,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    return UserProfile(
      id: json['id'] as String,
      name: json['name'] as String,
      skinType: json['skinType'] as String,
      primaryConcerns: List<String>.from(json['primaryConcerns'] as List),
      avatarConfig: json['avatarConfig'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String),
    );
  }
}