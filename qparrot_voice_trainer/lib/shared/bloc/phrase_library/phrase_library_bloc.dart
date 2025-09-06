import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../shared/models/models.dart';
import '../../../shared/repositories/repositories.dart';
import 'phrase_library_event.dart';
import 'phrase_library_state.dart';

class PhraseLibraryBloc extends Bloc<PhraseLibraryEvent, PhraseLibraryState> {
  final PhraseRepository _phraseRepository;
  StreamSubscription<List<Phrase>>? _phrasesSubscription;

  PhraseLibraryBloc({
    required PhraseRepository phraseRepository,
  })  : _phraseRepository = phraseRepository,
        super(const PhraseLibraryInitial()) {
    on<LoadPhrases>(_onLoadPhrases);
    on<AddPhrase>(_onAddPhrase);
    on<UpdatePhrase>(_onUpdatePhrase);
    on<DeletePhrase>(_onDeletePhrase);
    on<TogglePhraseActive>(_onTogglePhraseActive);
    on<SearchPhrases>(_onSearchPhrases);
    on<FilterPhrasesByType>(_onFilterPhrasesByType);
    on<FilterActivePhrasesOnly>(_onFilterActivePhrasesOnly);
    on<BulkToggleActive>(_onBulkToggleActive);
    on<BulkDeletePhrases>(_onBulkDeletePhrases);
    on<IncrementPhraseProgress>(_onIncrementPhraseProgress);
    on<ClearFilters>(_onClearFilters);
  }

  @override
  Future<void> close() {
    _phrasesSubscription?.cancel();
    return super.close();
  }

  Future<void> _onLoadPhrases(
    LoadPhrases event,
    Emitter<PhraseLibraryState> emit,
  ) async {
    try {
      emit(const PhraseLibraryLoading());

      // Cancel previous subscription
      await _phrasesSubscription?.cancel();

      // Subscribe to phrases stream
      _phrasesSubscription = _phraseRepository.watchAllPhrases().listen(
        (phrases) async {
          final statistics = await _calculateStatistics(phrases);
          final loadedState = PhraseLibraryLoaded(
            phrases: phrases,
            displayedPhrases: phrases,
            totalPhrases: statistics['total'] as int,
            activePhrases: statistics['active'] as int,
            phraseCountByType: statistics['byType'] as Map<PhraseType, int>,
          );

          if (!isClosed) {
            emit(loadedState);
          }
        },
        onError: (error) {
          if (!isClosed) {
            emit(PhraseLibraryError(message: 'Failed to load phrases: $error'));
          }
        },
      );
    } catch (e) {
      emit(PhraseLibraryError(message: 'Failed to initialize phrase loading: $e'));
    }
  }

  Future<Map<String, dynamic>> _calculateStatistics(List<Phrase> phrases) async {
    final total = phrases.length;
    final active = phrases.where((p) => p.isActive).length;
    final byType = <PhraseType, int>{};

    for (final type in PhraseType.values) {
      byType[type] = phrases.where((p) => p.type == type).length;
    }

    return {
      'total': total,
      'active': active,
      'byType': byType,
    };
  }

  Future<void> _onAddPhrase(
    AddPhrase event,
    Emitter<PhraseLibraryState> emit,
  ) async {
    try {
      if (state is PhraseLibraryLoaded) {
        final currentState = state as PhraseLibraryLoaded;
        emit(PhraseLibraryOperationInProgress(
          operationType: 'Adding phrase',
          currentPhrases: currentState.phrases,
        ));
      }

      await _phraseRepository.addPhrase(event.phrase);

      emit(const PhraseLibraryOperationSuccess(
        message: 'Phrase added successfully',
        operationType: 'add',
      ));

      // The stream will automatically emit the updated phrases
    } catch (e) {
      emit(PhraseLibraryError(message: 'Failed to add phrase: $e'));
    }
  }

  Future<void> _onUpdatePhrase(
    UpdatePhrase event,
    Emitter<PhraseLibraryState> emit,
  ) async {
    try {
      if (state is PhraseLibraryLoaded) {
        final currentState = state as PhraseLibraryLoaded;
        emit(PhraseLibraryOperationInProgress(
          operationType: 'Updating phrase',
          currentPhrases: currentState.phrases,
        ));
      }

      await _phraseRepository.updatePhrase(event.phrase);

      emit(const PhraseLibraryOperationSuccess(
        message: 'Phrase updated successfully',
        operationType: 'update',
      ));
    } catch (e) {
      emit(PhraseLibraryError(message: 'Failed to update phrase: $e'));
    }
  }

  Future<void> _onDeletePhrase(
    DeletePhrase event,
    Emitter<PhraseLibraryState> emit,
  ) async {
    try {
      if (state is PhraseLibraryLoaded) {
        final currentState = state as PhraseLibraryLoaded;
        emit(PhraseLibraryOperationInProgress(
          operationType: 'Deleting phrase',
          currentPhrases: currentState.phrases,
        ));
      }

      await _phraseRepository.deletePhrase(event.phraseId);

      emit(const PhraseLibraryOperationSuccess(
        message: 'Phrase deleted successfully',
        operationType: 'delete',
      ));
    } catch (e) {
      emit(PhraseLibraryError(message: 'Failed to delete phrase: $e'));
    }
  }

  Future<void> _onTogglePhraseActive(
    TogglePhraseActive event,
    Emitter<PhraseLibraryState> emit,
  ) async {
    try {
      await _phraseRepository.togglePhraseActive(event.phraseId);
    } catch (e) {
      emit(PhraseLibraryError(message: 'Failed to toggle phrase active state: $e'));
    }
  }

  Future<void> _onSearchPhrases(
    SearchPhrases event,
    Emitter<PhraseLibraryState> emit,
  ) async {
    if (state is PhraseLibraryLoaded) {
      final currentState = state as PhraseLibraryLoaded;
      final filteredPhrases = _applyFilters(
        currentState.phrases,
        searchQuery: event.query.isNotEmpty ? event.query : null,
        typeFilter: currentState.typeFilter,
        activeOnly: currentState.activeOnlyFilter,
      );

      emit(currentState.copyWith(
        displayedPhrases: filteredPhrases,
        searchQuery: event.query.isNotEmpty ? event.query : null,
      ));
    }
  }

  Future<void> _onFilterPhrasesByType(
    FilterPhrasesByType event,
    Emitter<PhraseLibraryState> emit,
  ) async {
    if (state is PhraseLibraryLoaded) {
      final currentState = state as PhraseLibraryLoaded;
      final filteredPhrases = _applyFilters(
        currentState.phrases,
        searchQuery: currentState.searchQuery,
        typeFilter: event.type,
        activeOnly: currentState.activeOnlyFilter,
      );

      emit(currentState.copyWith(
        displayedPhrases: filteredPhrases,
        typeFilter: event.type,
      ));
    }
  }

  Future<void> _onFilterActivePhrasesOnly(
    FilterActivePhrasesOnly event,
    Emitter<PhraseLibraryState> emit,
  ) async {
    if (state is PhraseLibraryLoaded) {
      final currentState = state as PhraseLibraryLoaded;
      final filteredPhrases = _applyFilters(
        currentState.phrases,
        searchQuery: currentState.searchQuery,
        typeFilter: currentState.typeFilter,
        activeOnly: event.activeOnly,
      );

      emit(currentState.copyWith(
        displayedPhrases: filteredPhrases,
        activeOnlyFilter: event.activeOnly,
      ));
    }
  }

  Future<void> _onBulkToggleActive(
    BulkToggleActive event,
    Emitter<PhraseLibraryState> emit,
  ) async {
    try {
      if (state is PhraseLibraryLoaded) {
        final currentState = state as PhraseLibraryLoaded;
        emit(PhraseLibraryOperationInProgress(
          operationType: 'Updating phrases',
          currentPhrases: currentState.phrases,
        ));
      }

      await _phraseRepository.bulkToggleActive(event.phraseIds, event.isActive);

      emit(PhraseLibraryOperationSuccess(
        message: '${event.phraseIds.length} phrases updated successfully',
        operationType: 'bulk_toggle',
      ));
    } catch (e) {
      emit(PhraseLibraryError(message: 'Failed to update phrases: $e'));
    }
  }

  Future<void> _onBulkDeletePhrases(
    BulkDeletePhrases event,
    Emitter<PhraseLibraryState> emit,
  ) async {
    try {
      if (state is PhraseLibraryLoaded) {
        final currentState = state as PhraseLibraryLoaded;
        emit(PhraseLibraryOperationInProgress(
          operationType: 'Deleting phrases',
          currentPhrases: currentState.phrases,
        ));
      }

      await _phraseRepository.bulkDelete(event.phraseIds);

      emit(PhraseLibraryOperationSuccess(
        message: '${event.phraseIds.length} phrases deleted successfully',
        operationType: 'bulk_delete',
      ));
    } catch (e) {
      emit(PhraseLibraryError(message: 'Failed to delete phrases: $e'));
    }
  }

  Future<void> _onIncrementPhraseProgress(
    IncrementPhraseProgress event,
    Emitter<PhraseLibraryState> emit,
  ) async {
    try {
      await _phraseRepository.incrementPhraseProgress(event.phraseId);
    } catch (e) {
      emit(PhraseLibraryError(message: 'Failed to update phrase progress: $e'));
    }
  }

  Future<void> _onClearFilters(
    ClearFilters event,
    Emitter<PhraseLibraryState> emit,
  ) async {
    if (state is PhraseLibraryLoaded) {
      final currentState = state as PhraseLibraryLoaded;
      emit(currentState.copyWith(
        displayedPhrases: currentState.phrases,
        searchQuery: null,
        typeFilter: null,
        activeOnlyFilter: false,
      ));
    }
  }

  List<Phrase> _applyFilters(
    List<Phrase> phrases, {
    String? searchQuery,
    PhraseType? typeFilter,
    bool activeOnly = false,
  }) {
    var filteredPhrases = phrases;

    // Apply search filter
    if (searchQuery?.isNotEmpty == true) {
      final lowercaseQuery = searchQuery!.toLowerCase();
      filteredPhrases = filteredPhrases
          .where((phrase) => phrase.name.toLowerCase().contains(lowercaseQuery))
          .toList();
    }

    // Apply type filter
    if (typeFilter != null) {
      filteredPhrases = filteredPhrases
          .where((phrase) => phrase.type == typeFilter)
          .toList();
    }

    // Apply active only filter
    if (activeOnly) {
      filteredPhrases = filteredPhrases
          .where((phrase) => phrase.isActive)
          .toList();
    }

    return filteredPhrases;
  }
}