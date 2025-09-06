import 'package:equatable/equatable.dart';

import '../../../shared/models/models.dart';

// Training Session Events
abstract class TrainingSessionEvent extends Equatable {
  const TrainingSessionEvent();

  @override
  List<Object?> get props => [];
}

class LoadTrainingSessions extends TrainingSessionEvent {
  const LoadTrainingSessions();
}

class StartTrainingSession extends TrainingSessionEvent {
  final List<String> phraseIds;
  final TrainingMode mode;
  final Map<String, dynamic>? configuration;

  const StartTrainingSession({
    required this.phraseIds,
    required this.mode,
    this.configuration,
  });

  @override
  List<Object?> get props => [phraseIds, mode, configuration];
}

class PauseTrainingSession extends TrainingSessionEvent {
  const PauseTrainingSession();
}

class ResumeTrainingSession extends TrainingSessionEvent {
  const ResumeTrainingSession();
}

class StopTrainingSession extends TrainingSessionEvent {
  const StopTrainingSession();
}

class NextPhrase extends TrainingSessionEvent {
  const NextPhrase();
}

class PreviousPhrase extends TrainingSessionEvent {
  const PreviousPhrase();
}

class JumpToPhrase extends TrainingSessionEvent {
  final int phraseIndex;

  const JumpToPhrase({required this.phraseIndex});

  @override
  List<Object> get props => [phraseIndex];
}

class RepeatCurrentPhrase extends TrainingSessionEvent {
  const RepeatCurrentPhrase();
}

class SkipCurrentPhrase extends TrainingSessionEvent {
  const SkipCurrentPhrase();
}

class UpdateSessionProgress extends TrainingSessionEvent {
  final String phraseId;
  final int repetitions;
  final Duration playTime;

  const UpdateSessionProgress({
    required this.phraseId,
    required this.repetitions,
    required this.playTime,
  });

  @override
  List<Object> get props => [phraseId, repetitions, playTime];
}

class SaveTrainingSession extends TrainingSessionEvent {
  final TrainingSession session;

  const SaveTrainingSession({required this.session});

  @override
  List<Object> get props => [session];
}

class DeleteTrainingSession extends TrainingSessionEvent {
  final String sessionId;

  const DeleteTrainingSession({required this.sessionId});

  @override
  List<Object> get props => [sessionId];
}

class GetSessionStatistics extends TrainingSessionEvent {
  final DateTime? startDate;
  final DateTime? endDate;

  const GetSessionStatistics({this.startDate, this.endDate});

  @override
  List<Object?> get props => [startDate, endDate];
}