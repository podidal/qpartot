import 'package:equatable/equatable.dart';

import '../../../shared/models/models.dart';

// Phrase Library Events
abstract class PhraseLibraryEvent extends Equatable {
  const PhraseLibraryEvent();

  @override
  List<Object?> get props => [];
}

class LoadPhrases extends PhraseLibraryEvent {
  const LoadPhrases();
}

class AddPhrase extends PhraseLibraryEvent {
  final Phrase phrase;

  const AddPhrase({required this.phrase});

  @override
  List<Object> get props => [phrase];
}

class UpdatePhrase extends PhraseLibraryEvent {
  final Phrase phrase;

  const UpdatePhrase({required this.phrase});

  @override
  List<Object> get props => [phrase];
}

class DeletePhrase extends PhraseLibraryEvent {
  final String phraseId;

  const DeletePhrase({required this.phraseId});

  @override
  List<Object> get props => [phraseId];
}

class TogglePhraseActive extends PhraseLibraryEvent {
  final String phraseId;

  const TogglePhraseActive({required this.phraseId});

  @override
  List<Object> get props => [phraseId];
}

class SearchPhrases extends PhraseLibraryEvent {
  final String query;

  const SearchPhrases({required this.query});

  @override
  List<Object> get props => [query];
}

class FilterPhrasesByType extends PhraseLibraryEvent {
  final PhraseType? type;

  const FilterPhrasesByType({this.type});

  @override
  List<Object?> get props => [type];
}

class FilterActivePhrasesOnly extends PhraseLibraryEvent {
  final bool activeOnly;

  const FilterActivePhrasesOnly({required this.activeOnly});

  @override
  List<Object> get props => [activeOnly];
}

class BulkToggleActive extends PhraseLibraryEvent {
  final List<String> phraseIds;
  final bool isActive;

  const BulkToggleActive({
    required this.phraseIds,
    required this.isActive,
  });

  @override
  List<Object> get props => [phraseIds, isActive];
}

class BulkDeletePhrases extends PhraseLibraryEvent {
  final List<String> phraseIds;

  const BulkDeletePhrases({required this.phraseIds});

  @override
  List<Object> get props => [phraseIds];
}

class IncrementPhraseProgress extends PhraseLibraryEvent {
  final String phraseId;

  const IncrementPhraseProgress({required this.phraseId});

  @override
  List<Object> get props => [phraseId];
}

class ClearFilters extends PhraseLibraryEvent {
  const ClearFilters();
}