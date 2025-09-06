import 'package:equatable/equatable.dart';

import '../../../shared/models/models.dart';

// Training Session States
abstract class TrainingSessionState extends Equatable {
  const TrainingSessionState();

  @override
  List<Object?> get props => [];
}

class TrainingSessionInitial extends TrainingSessionState {
  const TrainingSessionInitial();
}

class TrainingSessionLoading extends TrainingSessionState {
  const TrainingSessionLoading();
}

class TrainingSessionLoaded extends TrainingSessionState {
  final List<TrainingSession> sessions;
  final TrainingSession? activeSession;
  final Duration totalTrainingTime;
  final int totalRepetitions;
  final int completedSessions;

  const TrainingSessionLoaded({
    required this.sessions,
    this.activeSession,
    required this.totalTrainingTime,
    required this.totalRepetitions,
    required this.completedSessions,
  });

  @override
  List<Object?> get props => [
        sessions,
        activeSession,
        totalTrainingTime,
        totalRepetitions,
        completedSessions,
      ];
}

class TrainingSessionInProgress extends TrainingSessionState {
  final TrainingSession session;
  final List<Phrase> playlist;
  final Phrase currentPhrase;
  final int currentPhraseIndex;
  final Duration sessionTime;
  final int totalRepetitions;
  final Map<String, SessionPhraseStats> phraseStats;
  final bool isPaused;
  final DateTime? pausedAt;

  const TrainingSessionInProgress({
    required this.session,
    required this.playlist,
    required this.currentPhrase,
    required this.currentPhraseIndex,
    required this.sessionTime,
    required this.totalRepetitions,
    required this.phraseStats,
    this.isPaused = false,
    this.pausedAt,
  });

  @override
  List<Object?> get props => [
        session,
        playlist,
        currentPhrase,
        currentPhraseIndex,
        sessionTime,
        totalRepetitions,
        phraseStats,
        isPaused,
        pausedAt,
      ];

  TrainingSessionInProgress copyWith({
    TrainingSession? session,
    List<Phrase>? playlist,
    Phrase? currentPhrase,
    int? currentPhraseIndex,
    Duration? sessionTime,
    int? totalRepetitions,
    Map<String, SessionPhraseStats>? phraseStats,
    bool? isPaused,
    DateTime? pausedAt,
  }) {
    return TrainingSessionInProgress(
      session: session ?? this.session,
      playlist: playlist ?? this.playlist,
      currentPhrase: currentPhrase ?? this.currentPhrase,
      currentPhraseIndex: currentPhraseIndex ?? this.currentPhraseIndex,
      sessionTime: sessionTime ?? this.sessionTime,
      totalRepetitions: totalRepetitions ?? this.totalRepetitions,
      phraseStats: phraseStats ?? this.phraseStats,
      isPaused: isPaused ?? this.isPaused,
      pausedAt: pausedAt ?? this.pausedAt,
    );
  }

  bool get isFirstPhrase => currentPhraseIndex == 0;
  bool get isLastPhrase => currentPhraseIndex == playlist.length - 1;
  
  double get progress => playlist.isNotEmpty 
      ? (currentPhraseIndex + 1) / playlist.length 
      : 0.0;
}

class TrainingSessionPaused extends TrainingSessionState {
  final TrainingSessionInProgress previousState;

  const TrainingSessionPaused({required this.previousState});

  @override
  List<Object> get props => [previousState];
}

class TrainingSessionCompleted extends TrainingSessionState {
  final TrainingSession completedSession;
  final Duration totalTime;
  final int totalRepetitions;
  final Map<String, SessionPhraseStats> phraseStats;
  final List<Achievement> unlockedAchievements;

  const TrainingSessionCompleted({
    required this.completedSession,
    required this.totalTime,
    required this.totalRepetitions,
    required this.phraseStats,
    this.unlockedAchievements = const [],
  });

  @override
  List<Object> get props => [
        completedSession,
        totalTime,
        totalRepetitions,
        phraseStats,
        unlockedAchievements,
      ];
}

class TrainingSessionError extends TrainingSessionState {
  final String message;
  final String? errorCode;

  const TrainingSessionError({
    required this.message,
    this.errorCode,
  });

  @override
  List<Object?> get props => [message, errorCode];
}

class TrainingSessionStatistics extends TrainingSessionState {
  final Duration totalTrainingTime;
  final int totalRepetitions;
  final int completedSessions;
  final Map<DateTime, DailyStats> dailyStats;
  final Map<TrainingMode, int> sessionsByMode;
  final List<Phrase> mostPracticedPhrases;
  final double averageSessionLength;

  const TrainingSessionStatistics({
    required this.totalTrainingTime,
    required this.totalRepetitions,
    required this.completedSessions,
    required this.dailyStats,
    required this.sessionsByMode,
    required this.mostPracticedPhrases,
    required this.averageSessionLength,
  });

  @override
  List<Object> get props => [
        totalTrainingTime,
        totalRepetitions,
        completedSessions,
        dailyStats,
        sessionsByMode,
        mostPracticedPhrases,
        averageSessionLength,
      ];
}