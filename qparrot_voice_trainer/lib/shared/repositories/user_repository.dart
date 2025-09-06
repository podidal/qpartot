import 'dart:async';
import 'package:hive/hive.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/models.dart';

class UserRepositoryImpl implements UserRepository {
  final UserLocalDataSource _localDataSource;
  final UserRemoteDataSource? _remoteDataSource;
  final ConnectivityService _connectivityService;
  
  final StreamController<User?> _userController = 
      StreamController<User?>.broadcast();
  
  User? _currentUser;
  bool _isInitialized = false;

  UserRepositoryImpl({
    required UserLocalDataSource localDataSource,
    UserRemoteDataSource? remoteDataSource,
    required ConnectivityService connectivityService,
  })  : _localDataSource = localDataSource,
        _remoteDataSource = remoteDataSource,
        _connectivityService = connectivityService;

  Future<void> _ensureInitialized() async {
    if (!_isInitialized) {
      await _loadUser();
      _isInitialized = true;
    }
  }

  Future<void> _loadUser() async {
    try {
      _currentUser = await _localDataSource.getCurrentUser();
      _userController.add(_currentUser);

      if (await _connectivityService.isConnected() && _remoteDataSource != null && _currentUser != null) {
        await _syncWithRemote();
      }
    } catch (e) {
      _currentUser = null;
      _userController.add(_currentUser);
    }
  }

  Future<void> _syncWithRemote() async {
    try {
      if (_remoteDataSource == null || _currentUser == null) return;
      
      final remoteUser = await _remoteDataSource!.getUser(_currentUser!.id);
      if (remoteUser != null) {
        // Merge user data (local preferences may override remote)
        final mergedUser = _mergeUserData(_currentUser!, remoteUser);
        await _localDataSource.saveUser(mergedUser);
        _currentUser = mergedUser;
        _userController.add(_currentUser);
      }
    } catch (e) {
      print('Failed to sync user with remote: $e');
    }
  }

  User _mergeUserData(User local, User remote) {
    // Local preferences and last active time take precedence
    return remote.copyWith(
      preferences: local.preferences.isNotEmpty ? local.preferences : remote.preferences,
      lastActiveAt: local.lastActiveAt.isAfter(remote.lastActiveAt) 
          ? local.lastActiveAt 
          : remote.lastActiveAt,
    );
  }

  @override
  Future<User?> getCurrentUser() async {
    await _ensureInitialized();
    return _currentUser;
  }

  @override
  Future<void> saveUser(User user) async {
    await _localDataSource.saveUser(user);
    
    if (await _connectivityService.isConnected() && _remoteDataSource != null) {
      try {
        await _remoteDataSource!.saveUser(user);
      } catch (e) {
        print('Failed to save user to remote: $e');
      }
    }
    
    _currentUser = user;
    _userController.add(_currentUser);
  }

  @override
  Future<void> updateUserPreferences(Map<String, dynamic> preferences) async {
    if (_currentUser != null) {
      final updatedUser = _currentUser!.copyWith(
        preferences: {..._currentUser!.preferences, ...preferences},
      );
      await saveUser(updatedUser);
    }
  }

  @override
  Future<void> clearUser() async {
    await _localDataSource.clearUser();
    
    if (await _connectivityService.isConnected() && _remoteDataSource != null && _currentUser != null) {
      try {
        await _remoteDataSource!.deleteUser(_currentUser!.id);
      } catch (e) {
        print('Failed to delete user from remote: $e');
      }
    }
    
    _currentUser = null;
    _userController.add(_currentUser);
  }

  @override
  Future<void> updateLastActiveTime() async {
    if (_currentUser != null) {
      final updatedUser = _currentUser!.copyWith(lastActiveAt: DateTime.now());
      await saveUser(updatedUser);
    }
  }

  @override
  Future<bool> isFirstLaunch() async {
    return await _localDataSource.isFirstLaunch();
  }

  @override
  Future<void> markFirstLaunchComplete() async {
    await _localDataSource.markFirstLaunchComplete();
  }

  @override
  Stream<User?> watchCurrentUser() {
    _ensureInitialized();
    return _userController.stream;
  }

  void dispose() {
    _userController.close();
  }
}

class AchievementRepositoryImpl implements AchievementRepository {
  final AchievementLocalDataSource _localDataSource;
  final List<Achievement> _predefinedAchievements;
  
  final StreamController<List<Achievement>> _achievementsController = 
      StreamController<List<Achievement>>.broadcast();
  
  List<Achievement> _cachedAchievements = [];
  bool _isInitialized = false;

  AchievementRepositoryImpl({
    required AchievementLocalDataSource localDataSource,
    required List<Achievement> predefinedAchievements,
  })  : _localDataSource = localDataSource,
        _predefinedAchievements = predefinedAchievements;

  Future<void> _ensureInitialized() async {
    if (!_isInitialized) {
      await _loadAchievements();
      _isInitialized = true;
    }
  }

  Future<void> _loadAchievements() async {
    try {
      final localAchievements = await _localDataSource.getAllAchievements();
      
      // Merge predefined achievements with local progress
      _cachedAchievements = _mergeAchievements(_predefinedAchievements, localAchievements);
      
      _achievementsController.add(_cachedAchievements);
    } catch (e) {
      _cachedAchievements = _predefinedAchievements;
      _achievementsController.add(_cachedAchievements);
    }
  }

  List<Achievement> _mergeAchievements(List<Achievement> predefined, List<Achievement> local) {
    final Map<String, Achievement> achievementMap = {};
    
    // Add predefined achievements first
    for (final achievement in predefined) {
      achievementMap[achievement.id] = achievement;
    }
    
    // Override with local progress
    for (final achievement in local) {
      if (achievementMap.containsKey(achievement.id)) {
        achievementMap[achievement.id] = achievement;
      }
    }
    
    return achievementMap.values.toList();
  }

  @override
  Future<List<Achievement>> getAllAchievements() async {
    await _ensureInitialized();
    return List.from(_cachedAchievements);
  }

  @override
  Future<List<Achievement>> getUnlockedAchievements() async {
    await _ensureInitialized();
    return _cachedAchievements.where((achievement) => achievement.isUnlocked).toList();
  }

  @override
  Future<List<Achievement>> getPendingAchievements() async {
    await _ensureInitialized();
    return _cachedAchievements.where((achievement) => !achievement.isUnlocked).toList();
  }

  @override
  Future<void> unlockAchievement(String achievementId) async {
    await _ensureInitialized();
    
    final index = _cachedAchievements.indexWhere((a) => a.id == achievementId);
    if (index != -1 && !_cachedAchievements[index].isUnlocked) {
      final updatedAchievement = _cachedAchievements[index].copyWith(
        isUnlocked: true,
        unlockedAt: DateTime.now(),
        currentValue: _cachedAchievements[index].targetValue,
      );
      
      _cachedAchievements[index] = updatedAchievement;
      await _localDataSource.saveAchievement(updatedAchievement);
      
      _achievementsController.add(List.from(_cachedAchievements));
    }
  }

  @override
  Future<void> updateAchievementProgress(String achievementId, int newValue) async {
    await _ensureInitialized();
    
    final index = _cachedAchievements.indexWhere((a) => a.id == achievementId);
    if (index != -1) {
      final achievement = _cachedAchievements[index];
      final updatedAchievement = achievement.copyWith(currentValue: newValue);
      
      _cachedAchievements[index] = updatedAchievement;
      await _localDataSource.saveAchievement(updatedAchievement);
      
      // Check if achievement should be unlocked
      if (newValue >= achievement.targetValue && !achievement.isUnlocked) {
        await unlockAchievement(achievementId);
      } else {
        _achievementsController.add(List.from(_cachedAchievements));
      }
    }
  }

  @override
  Stream<List<Achievement>> watchAllAchievements() {
    _ensureInitialized();
    return _achievementsController.stream;
  }

  @override
  Stream<List<Achievement>> watchUnlockedAchievements() {
    return watchAllAchievements().map((achievements) =>
        achievements.where((achievement) => achievement.isUnlocked).toList()
    );
  }

  void dispose() {
    _achievementsController.close();
  }
}

// Data source interfaces
abstract class UserLocalDataSource {
  Future<User?> getCurrentUser();
  Future<void> saveUser(User user);
  Future<void> clearUser();
  Future<bool> isFirstLaunch();
  Future<void> markFirstLaunchComplete();
}

abstract class UserRemoteDataSource {
  Future<User?> getUser(String userId);
  Future<void> saveUser(User user);
  Future<void> deleteUser(String userId);
}

abstract class AchievementLocalDataSource {
  Future<List<Achievement>> getAllAchievements();
  Future<void> saveAchievement(Achievement achievement);
  Future<void> clearAll();
}

// Concrete implementations using Hive and SharedPreferences
class HiveUserLocalDataSource implements UserLocalDataSource {
  static const String _userBoxName = 'users';
  static const String _currentUserKey = 'current_user';
  
  late Box<User> _userBox;
  bool _isInitialized = false;

  Future<void> _ensureInitialized() async {
    if (!_isInitialized) {
      _userBox = await Hive.openBox<User>(_userBoxName);
      _isInitialized = true;
    }
  }

  @override
  Future<User?> getCurrentUser() async {
    await _ensureInitialized();
    return _userBox.get(_currentUserKey);
  }

  @override
  Future<void> saveUser(User user) async {
    await _ensureInitialized();
    await _userBox.put(_currentUserKey, user);
  }

  @override
  Future<void> clearUser() async {
    await _ensureInitialized();
    await _userBox.delete(_currentUserKey);
  }

  @override
  Future<bool> isFirstLaunch() async {
    final prefs = await SharedPreferences.getInstance();
    return !prefs.getBool('first_launch_complete') ?? true;
  }

  @override
  Future<void> markFirstLaunchComplete() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('first_launch_complete', true);
  }
}

class HiveAchievementLocalDataSource implements AchievementLocalDataSource {
  static const String _achievementBoxName = 'achievements';
  
  late Box<Achievement> _achievementBox;
  bool _isInitialized = false;

  Future<void> _ensureInitialized() async {
    if (!_isInitialized) {
      _achievementBox = await Hive.openBox<Achievement>(_achievementBoxName);
      _isInitialized = true;
    }
  }

  @override
  Future<List<Achievement>> getAllAchievements() async {
    await _ensureInitialized();
    return _achievementBox.values.toList();
  }

  @override
  Future<void> saveAchievement(Achievement achievement) async {
    await _ensureInitialized();
    await _achievementBox.put(achievement.id, achievement);
  }

  @override
  Future<void> clearAll() async {
    await _ensureInitialized();
    await _achievementBox.clear();
  }
}