import 'dart:async';

import '../models/models.dart';

abstract class PhraseRepository {
  // Basic CRUD operations
  Future<List<Phrase>> getAllPhrases();
  Future<Phrase?> getPhraseById(String id);
  Future<void> addPhrase(Phrase phrase);
  Future<void> updatePhrase(Phrase phrase);
  Future<void> deletePhrase(String phraseId);
  
  // Query operations
  Future<List<Phrase>> getActivePhrases();
  Future<List<Phrase>> getPhrasesByType(PhraseType type);
  Future<List<Phrase>> searchPhrases(String query);
  
  // Progress operations
  Future<void> updatePhraseProgress(String phraseId, int progress);
  Future<void> incrementPhraseProgress(String phraseId);
  
  // Batch operations
  Future<void> togglePhraseActive(String phraseId);
  Future<void> bulkToggleActive(List<String> phraseIds, bool isActive);
  Future<void> bulkDelete(List<String> phraseIds);
  
  // Stream operations for real-time updates
  Stream<List<Phrase>> watchAllPhrases();
  Stream<List<Phrase>> watchActivePhrases();
  Stream<Phrase?> watchPhrase(String phraseId);
  
  // Statistics
  Future<int> getTotalPhrasesCount();
  Future<int> getActivePhrasesCount();
  Future<Map<PhraseType, int>> getPhraseCountByType();
}

class PhraseRepositoryImpl implements PhraseRepository {
  final PhraseLocalDataSource _localDataSource;
  final PhraseRemoteDataSource? _remoteDataSource;
  final ConnectivityService _connectivityService;
  
  final StreamController<List<Phrase>> _phrasesController = 
      StreamController<List<Phrase>>.broadcast();
  
  List<Phrase> _cachedPhrases = [];
  bool _isInitialized = false;

  PhraseRepositoryImpl({
    required PhraseLocalDataSource localDataSource,
    PhraseRemoteDataSource? remoteDataSource,
    required ConnectivityService connectivityService,
  })  : _localDataSource = localDataSource,
        _remoteDataSource = remoteDataSource,
        _connectivityService = connectivityService;

  Future<void> _ensureInitialized() async {
    if (!_isInitialized) {
      await _loadPhrases();
      _isInitialized = true;
    }
  }

  Future<void> _loadPhrases() async {
    try {
      // Always load from local first
      final localPhrases = await _localDataSource.getAllPhrases();
      _cachedPhrases = localPhrases;
      _phrasesController.add(_cachedPhrases);

      // Sync with remote if connected
      if (await _connectivityService.isConnected() && _remoteDataSource != null) {
        await _syncWithRemote();
      }
    } catch (e) {
      // If local fails, fall back to empty list
      _cachedPhrases = [];
      _phrasesController.add(_cachedPhrases);
    }
  }

  Future<void> _syncWithRemote() async {
    try {
      if (_remoteDataSource == null) return;
      
      final remotePhrases = await _remoteDataSource!.getAllPhrases();
      final localPhrases = await _localDataSource.getAllPhrases();
      
      // Simple merge strategy: remote wins for conflicts
      final mergedPhrases = _mergePhrases(localPhrases, remotePhrases);
      
      // Update local storage
      await _localDataSource.clearAll();
      for (final phrase in mergedPhrases) {
        await _localDataSource.addPhrase(phrase);
      }
      
      _cachedPhrases = mergedPhrases;
      _phrasesController.add(_cachedPhrases);
    } catch (e) {
      // Sync failed, continue with local data
      print('Failed to sync with remote: $e');
    }
  }

  List<Phrase> _mergePhrases(List<Phrase> local, List<Phrase> remote) {
    final Map<String, Phrase> phraseMap = {};
    
    // Add local phrases first
    for (final phrase in local) {
      phraseMap[phrase.id] = phrase;
    }
    
    // Override with remote phrases (remote wins)
    for (final phrase in remote) {
      phraseMap[phrase.id] = phrase;
    }
    
    return phraseMap.values.toList();
  }

  @override
  Future<List<Phrase>> getAllPhrases() async {
    await _ensureInitialized();
    return List.from(_cachedPhrases);
  }

  @override
  Future<Phrase?> getPhraseById(String id) async {
    await _ensureInitialized();
    try {
      return _cachedPhrases.firstWhere((phrase) => phrase.id == id);
    } catch (e) {
      return null;
    }
  }

  @override
  Future<void> addPhrase(Phrase phrase) async {
    await _ensureInitialized();
    
    // Add to local storage
    await _localDataSource.addPhrase(phrase);
    
    // Add to remote if connected
    if (await _connectivityService.isConnected() && _remoteDataSource != null) {
      try {
        await _remoteDataSource!.addPhrase(phrase);
      } catch (e) {
        print('Failed to add phrase to remote: $e');
      }
    }
    
    // Update cache
    _cachedPhrases.add(phrase);
    _phrasesController.add(List.from(_cachedPhrases));
  }

  @override
  Future<void> updatePhrase(Phrase phrase) async {
    await _ensureInitialized();
    
    // Update local storage
    await _localDataSource.updatePhrase(phrase);
    
    // Update remote if connected
    if (await _connectivityService.isConnected() && _remoteDataSource != null) {
      try {
        await _remoteDataSource!.updatePhrase(phrase);
      } catch (e) {
        print('Failed to update phrase in remote: $e');
      }
    }
    
    // Update cache
    final index = _cachedPhrases.indexWhere((p) => p.id == phrase.id);
    if (index != -1) {
      _cachedPhrases[index] = phrase;
      _phrasesController.add(List.from(_cachedPhrases));
    }
  }

  @override
  Future<void> deletePhrase(String phraseId) async {
    await _ensureInitialized();
    
    // Delete from local storage
    await _localDataSource.deletePhrase(phraseId);
    
    // Delete from remote if connected
    if (await _connectivityService.isConnected() && _remoteDataSource != null) {
      try {
        await _remoteDataSource!.deletePhrase(phraseId);
      } catch (e) {
        print('Failed to delete phrase from remote: $e');
      }
    }
    
    // Update cache
    _cachedPhrases.removeWhere((phrase) => phrase.id == phraseId);
    _phrasesController.add(List.from(_cachedPhrases));
  }

  @override
  Future<List<Phrase>> getActivePhrases() async {
    await _ensureInitialized();
    return _cachedPhrases.where((phrase) => phrase.isActive).toList();
  }

  @override
  Future<List<Phrase>> getPhrasesByType(PhraseType type) async {
    await _ensureInitialized();
    return _cachedPhrases.where((phrase) => phrase.type == type).toList();
  }

  @override
  Future<List<Phrase>> searchPhrases(String query) async {
    await _ensureInitialized();
    final lowercaseQuery = query.toLowerCase();
    return _cachedPhrases.where((phrase) =>
        phrase.name.toLowerCase().contains(lowercaseQuery)
    ).toList();
  }

  @override
  Future<void> updatePhraseProgress(String phraseId, int progress) async {
    final phrase = await getPhraseById(phraseId);
    if (phrase != null) {
      final updatedPhrase = phrase.copyWith(
        progressPercentage: progress,
        lastPlayedAt: DateTime.now(),
      );
      await updatePhrase(updatedPhrase);
    }
  }

  @override
  Future<void> incrementPhraseProgress(String phraseId) async {
    final phrase = await getPhraseById(phraseId);
    if (phrase != null) {
      final newProgress = (phrase.progressPercentage + 1).clamp(0, 100);
      await updatePhraseProgress(phraseId, newProgress);
    }
  }

  @override
  Future<void> togglePhraseActive(String phraseId) async {
    final phrase = await getPhraseById(phraseId);
    if (phrase != null) {
      final updatedPhrase = phrase.copyWith(isActive: !phrase.isActive);
      await updatePhrase(updatedPhrase);
    }
  }

  @override
  Future<void> bulkToggleActive(List<String> phraseIds, bool isActive) async {
    for (final phraseId in phraseIds) {
      final phrase = await getPhraseById(phraseId);
      if (phrase != null) {
        final updatedPhrase = phrase.copyWith(isActive: isActive);
        await updatePhrase(updatedPhrase);
      }
    }
  }

  @override
  Future<void> bulkDelete(List<String> phraseIds) async {
    for (final phraseId in phraseIds) {
      await deletePhrase(phraseId);
    }
  }

  @override
  Stream<List<Phrase>> watchAllPhrases() {
    _ensureInitialized();
    return _phrasesController.stream;
  }

  @override
  Stream<List<Phrase>> watchActivePhrases() {
    return watchAllPhrases().map((phrases) =>
        phrases.where((phrase) => phrase.isActive).toList()
    );
  }

  @override
  Stream<Phrase?> watchPhrase(String phraseId) {
    return watchAllPhrases().map((phrases) {
      try {
        return phrases.firstWhere((phrase) => phrase.id == phraseId);
      } catch (e) {
        return null;
      }
    });
  }

  @override
  Future<int> getTotalPhrasesCount() async {
    await _ensureInitialized();
    return _cachedPhrases.length;
  }

  @override
  Future<int> getActivePhrasesCount() async {
    await _ensureInitialized();
    return _cachedPhrases.where((phrase) => phrase.isActive).length;
  }

  @override
  Future<Map<PhraseType, int>> getPhraseCountByType() async {
    await _ensureInitialized();
    final counts = <PhraseType, int>{};
    
    for (final type in PhraseType.values) {
      counts[type] = _cachedPhrases.where((phrase) => phrase.type == type).length;
    }
    
    return counts;
  }

  void dispose() {
    _phrasesController.close();
  }
}

// Data source interfaces
abstract class PhraseLocalDataSource {
  Future<List<Phrase>> getAllPhrases();
  Future<Phrase?> getPhraseById(String id);
  Future<void> addPhrase(Phrase phrase);
  Future<void> updatePhrase(Phrase phrase);
  Future<void> deletePhrase(String phraseId);
  Future<void> clearAll();
}

abstract class PhraseRemoteDataSource {
  Future<List<Phrase>> getAllPhrases();
  Future<Phrase?> getPhraseById(String id);
  Future<void> addPhrase(Phrase phrase);
  Future<void> updatePhrase(Phrase phrase);
  Future<void> deletePhrase(String phraseId);
}

abstract class ConnectivityService {
  Future<bool> isConnected();
  Stream<bool> get connectivityStream;
}