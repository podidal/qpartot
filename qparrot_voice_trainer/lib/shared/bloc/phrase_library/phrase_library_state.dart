import 'package:equatable/equatable.dart';

import '../../../shared/models/models.dart';

// Phrase Library States
abstract class PhraseLibraryState extends Equatable {
  const PhraseLibraryState();

  @override
  List<Object?> get props => [];
}

class PhraseLibraryInitial extends PhraseLibraryState {
  const PhraseLibraryInitial();
}

class PhraseLibraryLoading extends PhraseLibraryState {
  const PhraseLibraryLoading();
}

class PhraseLibraryLoaded extends PhraseLibraryState {
  final List<Phrase> phrases;
  final List<Phrase> displayedPhrases;
  final String? searchQuery;
  final PhraseType? typeFilter;
  final bool activeOnlyFilter;
  final int totalPhrases;
  final int activePhrases;
  final Map<PhraseType, int> phraseCountByType;

  const PhraseLibraryLoaded({
    required this.phrases,
    required this.displayedPhrases,
    this.searchQuery,
    this.typeFilter,
    this.activeOnlyFilter = false,
    required this.totalPhrases,
    required this.activePhrases,
    required this.phraseCountByType,
  });

  @override
  List<Object?> get props => [
        phrases,
        displayedPhrases,
        searchQuery,
        typeFilter,
        activeOnlyFilter,
        totalPhrases,
        activePhrases,
        phraseCountByType,
      ];

  PhraseLibraryLoaded copyWith({
    List<Phrase>? phrases,
    List<Phrase>? displayedPhrases,
    String? searchQuery,
    PhraseType? typeFilter,
    bool? activeOnlyFilter,
    int? totalPhrases,
    int? activePhrases,
    Map<PhraseType, int>? phraseCountByType,
  }) {
    return PhraseLibraryLoaded(
      phrases: phrases ?? this.phrases,
      displayedPhrases: displayedPhrases ?? this.displayedPhrases,
      searchQuery: searchQuery ?? this.searchQuery,
      typeFilter: typeFilter ?? this.typeFilter,
      activeOnlyFilter: activeOnlyFilter ?? this.activeOnlyFilter,
      totalPhrases: totalPhrases ?? this.totalPhrases,
      activePhrases: activePhrases ?? this.activePhrases,
      phraseCountByType: phraseCountByType ?? this.phraseCountByType,
    );
  }

  bool get hasFilters =>
      searchQuery?.isNotEmpty == true || typeFilter != null || activeOnlyFilter;

  bool get isEmpty => displayedPhrases.isEmpty;
  
  bool get hasActivePhrases => activePhrases > 0;
}

class PhraseLibraryError extends PhraseLibraryState {
  final String message;
  final String? errorCode;

  const PhraseLibraryError({
    required this.message,
    this.errorCode,
  });

  @override
  List<Object?> get props => [message, errorCode];
}

class PhraseLibraryOperationInProgress extends PhraseLibraryState {
  final String operationType;
  final List<Phrase> currentPhrases;

  const PhraseLibraryOperationInProgress({
    required this.operationType,
    required this.currentPhrases,
  });

  @override
  List<Object> get props => [operationType, currentPhrases];
}

class PhraseLibraryOperationSuccess extends PhraseLibraryState {
  final String message;
  final String operationType;

  const PhraseLibraryOperationSuccess({
    required this.message,
    required this.operationType,
  });

  @override
  List<Object> get props => [message, operationType];
}