import 'dart:async';

import '../models/models.dart';

abstract class TrainingSessionRepository {
  // Basic CRUD operations
  Future<List<TrainingSession>> getAllSessions();
  Future<TrainingSession?> getSessionById(String id);
  Future<void> addSession(TrainingSession session);
  Future<void> updateSession(TrainingSession session);
  Future<void> deleteSession(String sessionId);
  
  // Query operations
  Future<List<TrainingSession>> getSessionsByDateRange(DateTime start, DateTime end);
  Future<List<TrainingSession>> getSessionsByMode(TrainingMode mode);
  Future<List<TrainingSession>> getCompletedSessions();
  Future<TrainingSession?> getCurrentActiveSession();
  
  // Statistics operations
  Future<DailyStats> getDailyStats(DateTime date);
  Future<Map<DateTime, DailyStats>> getWeeklyStats(DateTime startOfWeek);
  Future<Map<DateTime, DailyStats>> getMonthlyStats(DateTime month);
  Future<Duration> getTotalTrainingTime();
  Future<int> getTotalRepetitions();
  
  // Stream operations
  Stream<List<TrainingSession>> watchAllSessions();
  Stream<TrainingSession?> watchActiveSession();
  Stream<DailyStats> watchDailyStats(DateTime date);
}

abstract class UserRepository {
  // Authentication operations
  Future<User?> getCurrentUser();
  Future<void> saveUser(User user);
  Future<void> updateUserPreferences(Map<String, dynamic> preferences);
  Future<void> clearUser();
  
  // Profile operations
  Future<void> updateLastActiveTime();
  Future<bool> isFirstLaunch();
  Future<void> markFirstLaunchComplete();
  
  // Stream operations
  Stream<User?> watchCurrentUser();
}

abstract class AchievementRepository {
  // Achievement operations
  Future<List<Achievement>> getAllAchievements();
  Future<List<Achievement>> getUnlockedAchievements();
  Future<List<Achievement>> getPendingAchievements();
  Future<void> unlockAchievement(String achievementId);
  Future<void> updateAchievementProgress(String achievementId, int newValue);
  
  // Stream operations
  Stream<List<Achievement>> watchAllAchievements();
  Stream<List<Achievement>> watchUnlockedAchievements();
}

class TrainingSessionRepositoryImpl implements TrainingSessionRepository {
  final TrainingSessionLocalDataSource _localDataSource;
  final TrainingSessionRemoteDataSource? _remoteDataSource;
  final ConnectivityService _connectivityService;
  
  final StreamController<List<TrainingSession>> _sessionsController = 
      StreamController<List<TrainingSession>>.broadcast();
  final StreamController<TrainingSession?> _activeSessionController = 
      StreamController<TrainingSession?>.broadcast();
  
  List<TrainingSession> _cachedSessions = [];
  TrainingSession? _currentActiveSession;
  bool _isInitialized = false;

  TrainingSessionRepositoryImpl({
    required TrainingSessionLocalDataSource localDataSource,
    TrainingSessionRemoteDataSource? remoteDataSource,
    required ConnectivityService connectivityService,
  })  : _localDataSource = localDataSource,
        _remoteDataSource = remoteDataSource,
        _connectivityService = connectivityService;

  Future<void> _ensureInitialized() async {
    if (!_isInitialized) {
      await _loadSessions();
      _isInitialized = true;
    }
  }

  Future<void> _loadSessions() async {
    try {
      final localSessions = await _localDataSource.getAllSessions();
      _cachedSessions = localSessions;
      _currentActiveSession = localSessions
          .cast<TrainingSession?>()
          .firstWhere((session) => session?.endTime == null, orElse: () => null);
      
      _sessionsController.add(_cachedSessions);
      _activeSessionController.add(_currentActiveSession);

      if (await _connectivityService.isConnected() && _remoteDataSource != null) {
        await _syncWithRemote();
      }
    } catch (e) {
      _cachedSessions = [];
      _currentActiveSession = null;
      _sessionsController.add(_cachedSessions);
      _activeSessionController.add(_currentActiveSession);
    }
  }

  Future<void> _syncWithRemote() async {
    try {
      if (_remoteDataSource == null) return;
      
      final remoteSessions = await _remoteDataSource!.getAllSessions();
      final localSessions = await _localDataSource.getAllSessions();
      
      final mergedSessions = _mergeSessions(localSessions, remoteSessions);
      
      await _localDataSource.clearAll();
      for (final session in mergedSessions) {
        await _localDataSource.addSession(session);
      }
      
      _cachedSessions = mergedSessions;
      _sessionsController.add(_cachedSessions);
    } catch (e) {
      print('Failed to sync sessions with remote: $e');
    }
  }

  List<TrainingSession> _mergeSessions(List<TrainingSession> local, List<TrainingSession> remote) {
    final Map<String, TrainingSession> sessionMap = {};
    
    for (final session in local) {
      sessionMap[session.id] = session;
    }
    
    for (final session in remote) {
      sessionMap[session.id] = session;
    }
    
    return sessionMap.values.toList()..sort((a, b) => b.startTime.compareTo(a.startTime));
  }

  @override
  Future<List<TrainingSession>> getAllSessions() async {
    await _ensureInitialized();
    return List.from(_cachedSessions);
  }

  @override
  Future<TrainingSession?> getSessionById(String id) async {
    await _ensureInitialized();
    try {
      return _cachedSessions.firstWhere((session) => session.id == id);
    } catch (e) {
      return null;
    }
  }

  @override
  Future<void> addSession(TrainingSession session) async {
    await _ensureInitialized();
    
    await _localDataSource.addSession(session);
    
    if (await _connectivityService.isConnected() && _remoteDataSource != null) {
      try {
        await _remoteDataSource!.addSession(session);
      } catch (e) {
        print('Failed to add session to remote: $e');
      }
    }
    
    _cachedSessions.insert(0, session);
    
    if (session.endTime == null) {
      _currentActiveSession = session;
      _activeSessionController.add(_currentActiveSession);
    }
    
    _sessionsController.add(List.from(_cachedSessions));
  }

  @override
  Future<void> updateSession(TrainingSession session) async {
    await _ensureInitialized();
    
    await _localDataSource.updateSession(session);
    
    if (await _connectivityService.isConnected() && _remoteDataSource != null) {
      try {
        await _remoteDataSource!.updateSession(session);
      } catch (e) {
        print('Failed to update session in remote: $e');
      }
    }
    
    final index = _cachedSessions.indexWhere((s) => s.id == session.id);
    if (index != -1) {
      _cachedSessions[index] = session;
      
      if (_currentActiveSession?.id == session.id) {
        _currentActiveSession = session.endTime == null ? session : null;
        _activeSessionController.add(_currentActiveSession);
      }
      
      _sessionsController.add(List.from(_cachedSessions));
    }
  }

  @override
  Future<void> deleteSession(String sessionId) async {
    await _ensureInitialized();
    
    await _localDataSource.deleteSession(sessionId);
    
    if (await _connectivityService.isConnected() && _remoteDataSource != null) {
      try {
        await _remoteDataSource!.deleteSession(sessionId);
      } catch (e) {
        print('Failed to delete session from remote: $e');
      }
    }
    
    _cachedSessions.removeWhere((session) => session.id == sessionId);
    
    if (_currentActiveSession?.id == sessionId) {
      _currentActiveSession = null;
      _activeSessionController.add(_currentActiveSession);
    }
    
    _sessionsController.add(List.from(_cachedSessions));
  }

  @override
  Future<List<TrainingSession>> getSessionsByDateRange(DateTime start, DateTime end) async {
    await _ensureInitialized();
    return _cachedSessions.where((session) =>
        session.startTime.isAfter(start) && session.startTime.isBefore(end)
    ).toList();
  }

  @override
  Future<List<TrainingSession>> getSessionsByMode(TrainingMode mode) async {
    await _ensureInitialized();
    return _cachedSessions.where((session) => session.mode == mode).toList();
  }

  @override
  Future<List<TrainingSession>> getCompletedSessions() async {
    await _ensureInitialized();
    return _cachedSessions.where((session) => session.isCompleted).toList();
  }

  @override
  Future<TrainingSession?> getCurrentActiveSession() async {
    await _ensureInitialized();
    return _currentActiveSession;
  }

  @override
  Future<DailyStats> getDailyStats(DateTime date) async {
    await _ensureInitialized();
    
    final dayStart = DateTime(date.year, date.month, date.day);
    final dayEnd = dayStart.add(const Duration(days: 1));
    
    final daySessions = await getSessionsByDateRange(dayStart, dayEnd);
    final completedSessions = daySessions.where((s) => s.isCompleted).toList();
    
    if (completedSessions.isEmpty) {
      return DailyStats.empty(date);
    }
    
    final totalTime = completedSessions.fold<Duration>(
      Duration.zero,
      (total, session) => total + session.totalDuration,
    );
    
    final totalRepetitions = completedSessions.fold<int>(
      0,
      (total, session) => total + session.totalRepetitions,
    );
    
    final activePhrases = completedSessions
        .expand((session) => session.phrasesUsed)
        .toSet()
        .length;
    
    final averageSessionLength = Duration(
      milliseconds: (totalTime.inMilliseconds / completedSessions.length).round(),
    );
    
    return DailyStats(
      date: date,
      totalTime: totalTime,
      totalRepetitions: totalRepetitions,
      activePhrases: activePhrases,
      averageSessionLength: averageSessionLength,
      completedSessions: completedSessions.length,
    );
  }

  @override
  Future<Map<DateTime, DailyStats>> getWeeklyStats(DateTime startOfWeek) async {
    final stats = <DateTime, DailyStats>{};
    
    for (int i = 0; i < 7; i++) {
      final date = startOfWeek.add(Duration(days: i));
      stats[date] = await getDailyStats(date);
    }
    
    return stats;
  }

  @override
  Future<Map<DateTime, DailyStats>> getMonthlyStats(DateTime month) async {
    final stats = <DateTime, DailyStats>{};
    final daysInMonth = DateTime(month.year, month.month + 1, 0).day;
    
    for (int i = 1; i <= daysInMonth; i++) {
      final date = DateTime(month.year, month.month, i);
      stats[date] = await getDailyStats(date);
    }
    
    return stats;
  }

  @override
  Future<Duration> getTotalTrainingTime() async {
    final completedSessions = await getCompletedSessions();
    return completedSessions.fold<Duration>(
      Duration.zero,
      (total, session) => total + session.totalDuration,
    );
  }

  @override
  Future<int> getTotalRepetitions() async {
    final completedSessions = await getCompletedSessions();
    return completedSessions.fold<int>(
      0,
      (total, session) => total + session.totalRepetitions,
    );
  }

  @override
  Stream<List<TrainingSession>> watchAllSessions() {
    _ensureInitialized();
    return _sessionsController.stream;
  }

  @override
  Stream<TrainingSession?> watchActiveSession() {
    _ensureInitialized();
    return _activeSessionController.stream;
  }

  @override
  Stream<DailyStats> watchDailyStats(DateTime date) {
    return watchAllSessions().asyncMap((_) => getDailyStats(date));
  }

  void dispose() {
    _sessionsController.close();
    _activeSessionController.close();
  }
}

// Data source interfaces
abstract class TrainingSessionLocalDataSource {
  Future<List<TrainingSession>> getAllSessions();
  Future<TrainingSession?> getSessionById(String id);
  Future<void> addSession(TrainingSession session);
  Future<void> updateSession(TrainingSession session);
  Future<void> deleteSession(String sessionId);
  Future<void> clearAll();
}

abstract class TrainingSessionRemoteDataSource {
  Future<List<TrainingSession>> getAllSessions();
  Future<TrainingSession?> getSessionById(String id);
  Future<void> addSession(TrainingSession session);
  Future<void> updateSession(TrainingSession session);
  Future<void> deleteSession(String sessionId);
}