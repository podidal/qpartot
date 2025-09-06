import 'dart:async';
import 'dart:math';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uuid/uuid.dart';

import '../../../shared/models/models.dart';
import '../../../shared/repositories/repositories.dart';
import 'training_session_event.dart';
import 'training_session_state.dart';

class TrainingSessionBloc extends Bloc<TrainingSessionEvent, TrainingSessionState> {
  final TrainingSessionRepository _sessionRepository;
  final PhraseRepository _phraseRepository;
  final AchievementRepository _achievementRepository;
  
  StreamSubscription<List<TrainingSession>>? _sessionsSubscription;
  Timer? _sessionTimer;
  DateTime? _sessionStartTime;
  DateTime? _pauseStartTime;
  Duration _pausedDuration = Duration.zero;
  
  final uuid = const Uuid();

  TrainingSessionBloc({
    required TrainingSessionRepository sessionRepository,
    required PhraseRepository phraseRepository,
    required AchievementRepository achievementRepository,
  })  : _sessionRepository = sessionRepository,
        _phraseRepository = phraseRepository,
        _achievementRepository = achievementRepository,
        super(const TrainingSessionInitial()) {
    on<LoadTrainingSessions>(_onLoadTrainingSessions);
    on<StartTrainingSession>(_onStartTrainingSession);
    on<PauseTrainingSession>(_onPauseTrainingSession);
    on<ResumeTrainingSession>(_onResumeTrainingSession);
    on<StopTrainingSession>(_onStopTrainingSession);
    on<NextPhrase>(_onNextPhrase);
    on<PreviousPhrase>(_onPreviousPhrase);
    on<JumpToPhrase>(_onJumpToPhrase);
    on<RepeatCurrentPhrase>(_onRepeatCurrentPhrase);
    on<SkipCurrentPhrase>(_onSkipCurrentPhrase);
    on<UpdateSessionProgress>(_onUpdateSessionProgress);
    on<SaveTrainingSession>(_onSaveTrainingSession);
    on<DeleteTrainingSession>(_onDeleteTrainingSession);
    on<GetSessionStatistics>(_onGetSessionStatistics);
  }

  @override
  Future<void> close() {
    _sessionTimer?.cancel();
    _sessionsSubscription?.cancel();
    return super.close();
  }

  Future<void> _onLoadTrainingSessions(
    LoadTrainingSessions event,
    Emitter<TrainingSessionState> emit,
  ) async {
    try {
      emit(const TrainingSessionLoading());

      await _sessionsSubscription?.cancel();

      _sessionsSubscription = _sessionRepository.watchAllSessions().listen(
        (sessions) async {
          final activeSession = await _sessionRepository.getCurrentActiveSession();
          final totalTime = await _sessionRepository.getTotalTrainingTime();
          final totalRepetitions = await _sessionRepository.getTotalRepetitions();
          final completedSessions = (await _sessionRepository.getCompletedSessions()).length;

          if (!isClosed) {
            emit(TrainingSessionLoaded(
              sessions: sessions,
              activeSession: activeSession,
              totalTrainingTime: totalTime,
              totalRepetitions: totalRepetitions,
              completedSessions: completedSessions,
            ));
          }
        },
        onError: (error) {
          if (!isClosed) {
            emit(TrainingSessionError(message: 'Failed to load sessions: $error'));
          }
        },
      );
    } catch (e) {
      emit(TrainingSessionError(message: 'Failed to initialize session loading: $e'));
    }
  }

  Future<void> _onStartTrainingSession(
    StartTrainingSession event,
    Emitter<TrainingSessionState> emit,
  ) async {
    try {
      // Load phrases for the session
      final allPhrases = await _phraseRepository.getAllPhrases();
      final sessionPhrases = allPhrases
          .where((phrase) => event.phraseIds.contains(phrase.id))
          .toList();

      if (sessionPhrases.isEmpty) {
        emit(const TrainingSessionError(message: 'No phrases selected for training'));
        return;
      }

      // Order phrases based on training mode
      final orderedPhrases = _orderPhrasesForMode(sessionPhrases, event.mode);

      // Create new training session
      final session = TrainingSession(
        id: uuid.v4(),
        startTime: DateTime.now(),
        totalDuration: Duration.zero,
        totalRepetitions: 0,
        phrasesUsed: event.phraseIds,
        mode: event.mode,
        phraseStats: {},
      );

      // Save session
      await _sessionRepository.addSession(session);

      // Initialize session state
      _sessionStartTime = DateTime.now();
      _pausedDuration = Duration.zero;

      // Start session timer
      _startSessionTimer();

      emit(TrainingSessionInProgress(
        session: session,
        playlist: orderedPhrases,
        currentPhrase: orderedPhrases.first,
        currentPhraseIndex: 0,
        sessionTime: Duration.zero,
        totalRepetitions: 0,
        phraseStats: {},
      ));
    } catch (e) {
      emit(TrainingSessionError(message: 'Failed to start training session: $e'));
    }
  }

  List<Phrase> _orderPhrasesForMode(List<Phrase> phrases, TrainingMode mode) {
    switch (mode) {
      case TrainingMode.sequential:
        return List.from(phrases);
      case TrainingMode.random:
        final shuffled = List.from(phrases);
        shuffled.shuffle();
        return shuffled;
      case TrainingMode.single:
        return [phrases.first]; // Just return the first phrase for single mode
    }
  }

  void _startSessionTimer() {
    _sessionTimer?.cancel();
    _sessionTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (state is TrainingSessionInProgress) {
        final currentState = state as TrainingSessionInProgress;
        if (!currentState.isPaused) {
          final elapsed = DateTime.now().difference(_sessionStartTime!) - _pausedDuration;
          
          add(UpdateSessionProgress(
            phraseId: currentState.currentPhrase.id,
            repetitions: 0, // Just for timer update
            playTime: Duration.zero, // Just for timer update
          ));

          if (!isClosed) {
            emit(currentState.copyWith(sessionTime: elapsed));
          }
        }
      }
    });
  }

  Future<void> _onPauseTrainingSession(
    PauseTrainingSession event,
    Emitter<TrainingSessionState> emit,
  ) async {
    if (state is TrainingSessionInProgress) {
      final currentState = state as TrainingSessionInProgress;
      _pauseStartTime = DateTime.now();
      
      emit(currentState.copyWith(
        isPaused: true,
        pausedAt: _pauseStartTime,
      ));
    }
  }

  Future<void> _onResumeTrainingSession(
    ResumeTrainingSession event,
    Emitter<TrainingSessionState> emit,
  ) async {
    if (state is TrainingSessionInProgress) {
      final currentState = state as TrainingSessionInProgress;
      
      if (_pauseStartTime != null) {
        _pausedDuration += DateTime.now().difference(_pauseStartTime!);
      }

      emit(currentState.copyWith(
        isPaused: false,
        pausedAt: null,
      ));
    }
  }

  Future<void> _onStopTrainingSession(
    StopTrainingSession event,
    Emitter<TrainingSessionState> emit,
  ) async {
    if (state is TrainingSessionInProgress) {
      final currentState = state as TrainingSessionInProgress;

      // Stop timer
      _sessionTimer?.cancel();

      // Calculate final session data
      final totalTime = DateTime.now().difference(_sessionStartTime!) - _pausedDuration;
      final completedSession = currentState.session.copyWith(
        endTime: DateTime.now(),
        totalDuration: totalTime,
        totalRepetitions: currentState.totalRepetitions,
        phraseStats: currentState.phraseStats,
      );

      // Save completed session
      await _sessionRepository.updateSession(completedSession);

      // Check for achievements
      final unlockedAchievements = await _checkAchievements(completedSession);

      emit(TrainingSessionCompleted(
        completedSession: completedSession,
        totalTime: totalTime,
        totalRepetitions: currentState.totalRepetitions,
        phraseStats: currentState.phraseStats,
        unlockedAchievements: unlockedAchievements,
      ));

      // Reset session tracking variables
      _sessionStartTime = null;
      _pausedDuration = Duration.zero;
      _pauseStartTime = null;
    }
  }

  Future<void> _onNextPhrase(
    NextPhrase event,
    Emitter<TrainingSessionState> emit,
  ) async {
    if (state is TrainingSessionInProgress) {
      final currentState = state as TrainingSessionInProgress;
      
      if (!currentState.isLastPhrase) {
        final nextIndex = currentState.currentPhraseIndex + 1;
        final nextPhrase = currentState.playlist[nextIndex];

        emit(currentState.copyWith(
          currentPhraseIndex: nextIndex,
          currentPhrase: nextPhrase,
        ));
      } else if (currentState.session.mode == TrainingMode.random) {
        // In random mode, reshuffle and continue
        final shuffledPlaylist = List.from(currentState.playlist);
        shuffledPlaylist.shuffle();
        
        emit(currentState.copyWith(
          playlist: shuffledPlaylist,
          currentPhraseIndex: 0,
          currentPhrase: shuffledPlaylist.first,
        ));
      } else if (currentState.session.mode == TrainingMode.sequential) {
        // In sequential mode, loop back to first
        emit(currentState.copyWith(
          currentPhraseIndex: 0,
          currentPhrase: currentState.playlist.first,
        ));
      }
      // For single mode, stay on the same phrase
    }
  }

  Future<void> _onPreviousPhrase(
    PreviousPhrase event,
    Emitter<TrainingSessionState> emit,
  ) async {
    if (state is TrainingSessionInProgress) {
      final currentState = state as TrainingSessionInProgress;
      
      if (!currentState.isFirstPhrase) {
        final prevIndex = currentState.currentPhraseIndex - 1;
        final prevPhrase = currentState.playlist[prevIndex];

        emit(currentState.copyWith(
          currentPhraseIndex: prevIndex,
          currentPhrase: prevPhrase,
        ));
      } else {
        // Go to last phrase
        final lastIndex = currentState.playlist.length - 1;
        emit(currentState.copyWith(
          currentPhraseIndex: lastIndex,
          currentPhrase: currentState.playlist[lastIndex],
        ));
      }
    }
  }

  Future<void> _onJumpToPhrase(
    JumpToPhrase event,
    Emitter<TrainingSessionState> emit,
  ) async {
    if (state is TrainingSessionInProgress) {
      final currentState = state as TrainingSessionInProgress;
      
      if (event.phraseIndex >= 0 && event.phraseIndex < currentState.playlist.length) {
        emit(currentState.copyWith(
          currentPhraseIndex: event.phraseIndex,
          currentPhrase: currentState.playlist[event.phraseIndex],
        ));
      }
    }
  }

  Future<void> _onRepeatCurrentPhrase(
    RepeatCurrentPhrase event,
    Emitter<TrainingSessionState> emit,
  ) async {
    if (state is TrainingSessionInProgress) {
      final currentState = state as TrainingSessionInProgress;
      
      // Update phrase stats for repetition
      final phraseId = currentState.currentPhrase.id;
      final currentStats = currentState.phraseStats[phraseId] ?? 
          const SessionPhraseStats(repetitions: 0, totalPlayTime: Duration.zero);
      
      final updatedStats = currentStats.copyWith(
        repetitions: currentStats.repetitions + 1,
      );

      final updatedPhraseStats = Map<String, SessionPhraseStats>.from(currentState.phraseStats);
      updatedPhraseStats[phraseId] = updatedStats;

      // Update phrase progress in repository
      await _phraseRepository.incrementPhraseProgress(phraseId);

      emit(currentState.copyWith(
        totalRepetitions: currentState.totalRepetitions + 1,
        phraseStats: updatedPhraseStats,
      ));
    }
  }

  Future<void> _onSkipCurrentPhrase(
    SkipCurrentPhrase event,
    Emitter<TrainingSessionState> emit,
  ) async {
    if (state is TrainingSessionInProgress) {
      final currentState = state as TrainingSessionInProgress;
      
      // Update phrase stats for skip
      final phraseId = currentState.currentPhrase.id;
      final currentStats = currentState.phraseStats[phraseId] ?? 
          const SessionPhraseStats(repetitions: 0, totalPlayTime: Duration.zero);
      
      final updatedStats = currentStats.copyWith(
        skipCount: currentStats.skipCount + 1,
      );

      final updatedPhraseStats = Map<String, SessionPhraseStats>.from(currentState.phraseStats);
      updatedPhraseStats[phraseId] = updatedStats;

      emit(currentState.copyWith(phraseStats: updatedPhraseStats));

      // Move to next phrase
      add(const NextPhrase());
    }
  }

  Future<void> _onUpdateSessionProgress(
    UpdateSessionProgress event,
    Emitter<TrainingSessionState> emit,
  ) async {
    if (state is TrainingSessionInProgress) {
      final currentState = state as TrainingSessionInProgress;
      
      final currentStats = currentState.phraseStats[event.phraseId] ?? 
          const SessionPhraseStats(repetitions: 0, totalPlayTime: Duration.zero);
      
      final updatedStats = currentStats.copyWith(
        repetitions: currentStats.repetitions + event.repetitions,
        totalPlayTime: currentStats.totalPlayTime + event.playTime,
      );

      final updatedPhraseStats = Map<String, SessionPhraseStats>.from(currentState.phraseStats);
      updatedPhraseStats[event.phraseId] = updatedStats;

      emit(currentState.copyWith(
        totalRepetitions: currentState.totalRepetitions + event.repetitions,
        phraseStats: updatedPhraseStats,
      ));
    }
  }

  Future<void> _onSaveTrainingSession(
    SaveTrainingSession event,
    Emitter<TrainingSessionState> emit,
  ) async {
    try {
      await _sessionRepository.addSession(event.session);
    } catch (e) {
      emit(TrainingSessionError(message: 'Failed to save training session: $e'));
    }
  }

  Future<void> _onDeleteTrainingSession(
    DeleteTrainingSession event,
    Emitter<TrainingSessionState> emit,
  ) async {
    try {
      await _sessionRepository.deleteSession(event.sessionId);
    } catch (e) {
      emit(TrainingSessionError(message: 'Failed to delete training session: $e'));
    }
  }

  Future<void> _onGetSessionStatistics(
    GetSessionStatistics event,
    Emitter<TrainingSessionState> emit,
  ) async {
    try {
      final now = DateTime.now();
      final startDate = event.startDate ?? DateTime(now.year, now.month, 1);
      final endDate = event.endDate ?? now;

      final sessions = await _sessionRepository.getSessionsByDateRange(startDate, endDate);
      final completedSessions = sessions.where((s) => s.isCompleted).toList();

      final totalTime = await _sessionRepository.getTotalTrainingTime();
      final totalRepetitions = await _sessionRepository.getTotalRepetitions();

      // Calculate daily stats
      final dailyStats = <DateTime, DailyStats>{};
      for (final session in completedSessions) {
        final sessionDate = DateTime(
          session.startTime.year,
          session.startTime.month,
          session.startTime.day,
        );
        
        if (!dailyStats.containsKey(sessionDate)) {
          dailyStats[sessionDate] = await _sessionRepository.getDailyStats(sessionDate);
        }
      }

      // Group sessions by mode
      final sessionsByMode = <TrainingMode, int>{};
      for (final mode in TrainingMode.values) {
        sessionsByMode[mode] = completedSessions.where((s) => s.mode == mode).length;
      }

      // Get most practiced phrases
      final phraseRepetitions = <String, int>{};
      for (final session in completedSessions) {
        for (final entry in session.phraseStats.entries) {
          phraseRepetitions[entry.key] = (phraseRepetitions[entry.key] ?? 0) + entry.value.repetitions;
        }
      }

      final allPhrases = await _phraseRepository.getAllPhrases();
      final mostPracticedPhrases = phraseRepetitions.entries
          .map((entry) => MapEntry(
                allPhrases.firstWhere((p) => p.id == entry.key),
                entry.value,
              ))
          .toList()
        ..sort((a, b) => b.value.compareTo(a.value));

      final averageSessionLength = completedSessions.isNotEmpty
          ? totalTime.inMinutes / completedSessions.length
          : 0.0;

      emit(TrainingSessionStatistics(
        totalTrainingTime: totalTime,
        totalRepetitions: totalRepetitions,
        completedSessions: completedSessions.length,
        dailyStats: dailyStats,
        sessionsByMode: sessionsByMode,
        mostPracticedPhrases: mostPracticedPhrases.take(10).map((e) => e.key).toList(),
        averageSessionLength: averageSessionLength,
      ));
    } catch (e) {
      emit(TrainingSessionError(message: 'Failed to get session statistics: $e'));
    }
  }

  Future<List<Achievement>> _checkAchievements(TrainingSession session) async {
    final unlockedAchievements = <Achievement>();
    
    try {
      final allAchievements = await _achievementRepository.getAllAchievements();
      final totalSessions = await _sessionRepository.getCompletedSessions();
      final totalTime = await _sessionRepository.getTotalTrainingTime();
      final totalRepetitions = await _sessionRepository.getTotalRepetitions();

      for (final achievement in allAchievements) {
        if (!achievement.isUnlocked) {
          bool shouldUnlock = false;
          int currentValue = 0;

          switch (achievement.type) {
            case AchievementType.totalSessions:
              currentValue = totalSessions.length;
              shouldUnlock = currentValue >= achievement.targetValue;
              break;
            case AchievementType.totalTime:
              currentValue = totalTime.inMinutes;
              shouldUnlock = currentValue >= achievement.targetValue;
              break;
            case AchievementType.repetitions:
              currentValue = totalRepetitions;
              shouldUnlock = currentValue >= achievement.targetValue;
              break;
            default:
              continue;
          }

          await _achievementRepository.updateAchievementProgress(achievement.id, currentValue);

          if (shouldUnlock) {
            await _achievementRepository.unlockAchievement(achievement.id);
            unlockedAchievements.add(achievement.copyWith(
              isUnlocked: true,
              currentValue: currentValue,
            ));
          }
        }
      }
    } catch (e) {
      print('Error checking achievements: $e');
    }

    return unlockedAchievements;
  }
}