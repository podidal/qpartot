import 'package:equatable/equatable.dart';

class DailyStats extends Equatable {
  final DateTime date;
  final Duration totalTime;
  final int totalRepetitions;
  final int activePhrases;
  final Duration averageSessionLength;
  final int completedSessions;

  const DailyStats({
    required this.date,
    required this.totalTime,
    required this.totalRepetitions,
    required this.activePhrases,
    required this.averageSessionLength,
    required this.completedSessions,
  });

  factory DailyStats.empty(DateTime date) => DailyStats(
        date: date,
        totalTime: Duration.zero,
        totalRepetitions: 0,
        activePhrases: 0,
        averageSessionLength: Duration.zero,
        completedSessions: 0,
      );

  factory DailyStats.fromJson(Map<String, dynamic> json) => DailyStats(
        date: DateTime.parse(json['date'] as String),
        totalTime: Duration(milliseconds: json['totalTime'] as int),
        totalRepetitions: json['totalRepetitions'] as int,
        activePhrases: json['activePhrases'] as int,
        averageSessionLength:
            Duration(milliseconds: json['averageSessionLength'] as int),
        completedSessions: json['completedSessions'] as int,
      );

  Map<String, dynamic> toJson() => {
        'date': date.toIso8601String(),
        'totalTime': totalTime.inMilliseconds,
        'totalRepetitions': totalRepetitions,
        'activePhrases': activePhrases,
        'averageSessionLength': averageSessionLength.inMilliseconds,
        'completedSessions': completedSessions,
      };

  DailyStats copyWith({
    DateTime? date,
    Duration? totalTime,
    int? totalRepetitions,
    int? activePhrases,
    Duration? averageSessionLength,
    int? completedSessions,
  }) {
    return DailyStats(
      date: date ?? this.date,
      totalTime: totalTime ?? this.totalTime,
      totalRepetitions: totalRepetitions ?? this.totalRepetitions,
      activePhrases: activePhrases ?? this.activePhrases,
      averageSessionLength: averageSessionLength ?? this.averageSessionLength,
      completedSessions: completedSessions ?? this.completedSessions,
    );
  }

  bool get hasActivity => totalRepetitions > 0 || completedSessions > 0;

  double get averageRepetitionsPerSession {
    if (completedSessions == 0) return 0.0;
    return totalRepetitions / completedSessions;
  }

  @override
  List<Object?> get props => [
        date,
        totalTime,
        totalRepetitions,
        activePhrases,
        averageSessionLength,
        completedSessions,
      ];
}

enum AchievementType {
  phrasesMastered,
  streakDays,
  totalSessions,
  totalTime,
  repetitions,
}

class Achievement extends Equatable {
  final String id;
  final String title;
  final String description;
  final String iconPath;
  final AchievementType type;
  final int targetValue;
  final int currentValue;
  final DateTime? unlockedAt;
  final bool isUnlocked;

  const Achievement({
    required this.id,
    required this.title,
    required this.description,
    required this.iconPath,
    required this.type,
    required this.targetValue,
    this.currentValue = 0,
    this.unlockedAt,
    this.isUnlocked = false,
  });

  factory Achievement.fromJson(Map<String, dynamic> json) => Achievement(
        id: json['id'] as String,
        title: json['title'] as String,
        description: json['description'] as String,
        iconPath: json['iconPath'] as String,
        type: AchievementType.values.byName(json['type'] as String),
        targetValue: json['targetValue'] as int,
        currentValue: json['currentValue'] as int? ?? 0,
        unlockedAt: json['unlockedAt'] != null
            ? DateTime.parse(json['unlockedAt'] as String)
            : null,
        isUnlocked: json['isUnlocked'] as bool? ?? false,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'description': description,
        'iconPath': iconPath,
        'type': type.name,
        'targetValue': targetValue,
        'currentValue': currentValue,
        'unlockedAt': unlockedAt?.toIso8601String(),
        'isUnlocked': isUnlocked,
      };

  Achievement copyWith({
    String? id,
    String? title,
    String? description,
    String? iconPath,
    AchievementType? type,
    int? targetValue,
    int? currentValue,
    DateTime? unlockedAt,
    bool? isUnlocked,
  }) {
    return Achievement(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      iconPath: iconPath ?? this.iconPath,
      type: type ?? this.type,
      targetValue: targetValue ?? this.targetValue,
      currentValue: currentValue ?? this.currentValue,
      unlockedAt: unlockedAt ?? this.unlockedAt,
      isUnlocked: isUnlocked ?? this.isUnlocked,
    );
  }

  double get progressPercentage {
    if (targetValue == 0) return 0.0;
    return (currentValue / targetValue * 100).clamp(0.0, 100.0);
  }

  @override
  List<Object?> get props => [
        id,
        title,
        description,
        iconPath,
        type,
        targetValue,
        currentValue,
        unlockedAt,
        isUnlocked,
      ];
}