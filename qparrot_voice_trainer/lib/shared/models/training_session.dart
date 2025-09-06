import 'package:equatable/equatable.dart';
import 'package:hive/hive.dart';

part 'training_session.g.dart';

enum TrainingMode {
  sequential,
  random,
  single,
}

@HiveType(typeId: 1)
class SessionPhraseStats extends Equatable {
  @HiveField(0)
  final int repetitions;

  @HiveField(1)
  final Duration totalPlayTime;

  @HiveField(2)
  final int skipCount;

  const SessionPhraseStats({
    required this.repetitions,
    required this.totalPlayTime,
    this.skipCount = 0,
  });

  factory SessionPhraseStats.fromJson(Map<String, dynamic> json) =>
      SessionPhraseStats(
        repetitions: json['repetitions'] as int,
        totalPlayTime: Duration(milliseconds: json['totalPlayTime'] as int),
        skipCount: json['skipCount'] as int? ?? 0,
      );

  Map<String, dynamic> toJson() => {
        'repetitions': repetitions,
        'totalPlayTime': totalPlayTime.inMilliseconds,
        'skipCount': skipCount,
      };

  SessionPhraseStats copyWith({
    int? repetitions,
    Duration? totalPlayTime,
    int? skipCount,
  }) {
    return SessionPhraseStats(
      repetitions: repetitions ?? this.repetitions,
      totalPlayTime: totalPlayTime ?? this.totalPlayTime,
      skipCount: skipCount ?? this.skipCount,
    );
  }

  @override
  List<Object?> get props => [repetitions, totalPlayTime, skipCount];
}

@HiveType(typeId: 2)
class TrainingSession extends Equatable {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final DateTime startTime;

  @HiveField(2)
  final DateTime? endTime;

  @HiveField(3)
  final Duration totalDuration;

  @HiveField(4)
  final int totalRepetitions;

  @HiveField(5)
  final List<String> phrasesUsed;

  @HiveField(6)
  final TrainingMode mode;

  @HiveField(7)
  final Map<String, SessionPhraseStats> phraseStats;

  const TrainingSession({
    required this.id,
    required this.startTime,
    this.endTime,
    required this.totalDuration,
    required this.totalRepetitions,
    required this.phrasesUsed,
    required this.mode,
    required this.phraseStats,
  });

  factory TrainingSession.fromJson(Map<String, dynamic> json) =>
      TrainingSession(
        id: json['id'] as String,
        startTime: DateTime.parse(json['startTime'] as String),
        endTime: json['endTime'] != null
            ? DateTime.parse(json['endTime'] as String)
            : null,
        totalDuration: Duration(milliseconds: json['totalDuration'] as int),
        totalRepetitions: json['totalRepetitions'] as int,
        phrasesUsed: List<String>.from(json['phrasesUsed'] as List),
        mode: TrainingMode.values.byName(json['mode'] as String),
        phraseStats: (json['phraseStats'] as Map<String, dynamic>).map(
          (key, value) => MapEntry(
            key,
            SessionPhraseStats.fromJson(value as Map<String, dynamic>),
          ),
        ),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'startTime': startTime.toIso8601String(),
        'endTime': endTime?.toIso8601String(),
        'totalDuration': totalDuration.inMilliseconds,
        'totalRepetitions': totalRepetitions,
        'phrasesUsed': phrasesUsed,
        'mode': mode.name,
        'phraseStats': phraseStats.map(
          (key, value) => MapEntry(key, value.toJson()),
        ),
      };

  TrainingSession copyWith({
    String? id,
    DateTime? startTime,
    DateTime? endTime,
    Duration? totalDuration,
    int? totalRepetitions,
    List<String>? phrasesUsed,
    TrainingMode? mode,
    Map<String, SessionPhraseStats>? phraseStats,
  }) {
    return TrainingSession(
      id: id ?? this.id,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      totalDuration: totalDuration ?? this.totalDuration,
      totalRepetitions: totalRepetitions ?? this.totalRepetitions,
      phrasesUsed: phrasesUsed ?? this.phrasesUsed,
      mode: mode ?? this.mode,
      phraseStats: phraseStats ?? this.phraseStats,
    );
  }

  bool get isCompleted => endTime != null;

  double get averagePhrasesPerMinute {
    if (totalDuration.inMinutes == 0) return 0.0;
    return totalRepetitions / totalDuration.inMinutes;
  }

  @override
  List<Object?> get props => [
        id,
        startTime,
        endTime,
        totalDuration,
        totalRepetitions,
        phrasesUsed,
        mode,
        phraseStats,
      ];
}