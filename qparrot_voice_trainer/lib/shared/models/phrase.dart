import 'package:equatable/equatable.dart';
import 'package:hive/hive.dart';

part 'phrase.g.dart';

enum PhraseType {
  userRecorded,
  standard,
}

@HiveType(typeId: 0)
class Phrase extends Equatable {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String name;

  @HiveField(2)
  final String audioFilePath;

  @HiveField(3)
  final Duration duration;

  @HiveField(4)
  final int progressPercentage;

  @HiveField(5)
  final bool isActive;

  @HiveField(6)
  final DateTime createdAt;

  @HiveField(7)
  final DateTime lastPlayedAt;

  @HiveField(8)
  final PhraseType type;

  const Phrase({
    required this.id,
    required this.name,
    required this.audioFilePath,
    required this.duration,
    this.progressPercentage = 0,
    this.isActive = false,
    required this.createdAt,
    required this.lastPlayedAt,
    required this.type,
  });

  factory Phrase.fromJson(Map<String, dynamic> json) => Phrase(
        id: json['id'] as String,
        name: json['name'] as String,
        audioFilePath: json['audioFilePath'] as String,
        duration: Duration(milliseconds: json['duration'] as int),
        progressPercentage: json['progressPercentage'] as int? ?? 0,
        isActive: json['isActive'] as bool? ?? false,
        createdAt: DateTime.parse(json['createdAt'] as String),
        lastPlayedAt: DateTime.parse(json['lastPlayedAt'] as String),
        type: PhraseType.values.byName(json['type'] as String),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'audioFilePath': audioFilePath,
        'duration': duration.inMilliseconds,
        'progressPercentage': progressPercentage,
        'isActive': isActive,
        'createdAt': createdAt.toIso8601String(),
        'lastPlayedAt': lastPlayedAt.toIso8601String(),
        'type': type.name,
      };

  Phrase copyWith({
    String? id,
    String? name,
    String? audioFilePath,
    Duration? duration,
    int? progressPercentage,
    bool? isActive,
    DateTime? createdAt,
    DateTime? lastPlayedAt,
    PhraseType? type,
  }) {
    return Phrase(
      id: id ?? this.id,
      name: name ?? this.name,
      audioFilePath: audioFilePath ?? this.audioFilePath,
      duration: duration ?? this.duration,
      progressPercentage: progressPercentage ?? this.progressPercentage,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
      lastPlayedAt: lastPlayedAt ?? this.lastPlayedAt,
      type: type ?? this.type,
    );
  }

  @override
  List<Object?> get props => [
        id,
        name,
        audioFilePath,
        duration,
        progressPercentage,
        isActive,
        createdAt,
        lastPlayedAt,
        type,
      ];
}