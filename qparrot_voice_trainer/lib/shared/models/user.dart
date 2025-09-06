import 'package:equatable/equatable.dart';
import 'package:hive/hive.dart';

part 'user.g.dart';

@HiveType(typeId: 3)
class User extends Equatable {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String? email;

  @HiveField(2)
  final String? displayName;

  @HiveField(3)
  final String? photoUrl;

  @HiveField(4)
  final bool isGuest;

  @HiveField(5)
  final DateTime createdAt;

  @HiveField(6)
  final DateTime lastActiveAt;

  @HiveField(7)
  final Map<String, dynamic> preferences;

  const User({
    required this.id,
    this.email,
    this.displayName,
    this.photoUrl,
    this.isGuest = false,
    required this.createdAt,
    required this.lastActiveAt,
    this.preferences = const {},
  });

  factory User.guest() => User(
        id: 'guest_user',
        isGuest: true,
        createdAt: DateTime.now(),
        lastActiveAt: DateTime.now(),
      );

  factory User.fromJson(Map<String, dynamic> json) => User(
        id: json['id'] as String,
        email: json['email'] as String?,
        displayName: json['displayName'] as String?,
        photoUrl: json['photoUrl'] as String?,
        isGuest: json['isGuest'] as bool? ?? false,
        createdAt: DateTime.parse(json['createdAt'] as String),
        lastActiveAt: DateTime.parse(json['lastActiveAt'] as String),
        preferences: Map<String, dynamic>.from(
          json['preferences'] as Map? ?? {},
        ),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'email': email,
        'displayName': displayName,
        'photoUrl': photoUrl,
        'isGuest': isGuest,
        'createdAt': createdAt.toIso8601String(),
        'lastActiveAt': lastActiveAt.toIso8601String(),
        'preferences': preferences,
      };

  User copyWith({
    String? id,
    String? email,
    String? displayName,
    String? photoUrl,
    bool? isGuest,
    DateTime? createdAt,
    DateTime? lastActiveAt,
    Map<String, dynamic>? preferences,
  }) {
    return User(
      id: id ?? this.id,
      email: email ?? this.email,
      displayName: displayName ?? this.displayName,
      photoUrl: photoUrl ?? this.photoUrl,
      isGuest: isGuest ?? this.isGuest,
      createdAt: createdAt ?? this.createdAt,
      lastActiveAt: lastActiveAt ?? this.lastActiveAt,
      preferences: preferences ?? this.preferences,
    );
  }

  String get displayLabel => displayName ?? email ?? 'Guest User';

  @override
  List<Object?> get props => [
        id,
        email,
        displayName,
        photoUrl,
        isGuest,
        createdAt,
        lastActiveAt,
        preferences,
      ];
}