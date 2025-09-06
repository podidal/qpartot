import 'package:equatable/equatable.dart';

enum ParrotState {
  idle,
  listening,
  speaking,
  celebrating,
  sleeping,
  excited,
  bored,
}

enum ParrotInteraction {
  tap,
  doubleTap,
  longPress,
  swipeLeft,
  swipeRight,
}

class ParrotCharacterData extends Equatable {
  final ParrotState currentState;
  final String? speechText;
  final double energyLevel; // 0.0 to 1.0
  final double attentionLevel; // 0.0 to 1.0
  final int interactionCount;
  final DateTime lastInteractionTime;

  const ParrotCharacterData({
    this.currentState = ParrotState.idle,
    this.speechText,
    this.energyLevel = 0.5,
    this.attentionLevel = 0.5,
    this.interactionCount = 0,
    required this.lastInteractionTime,
  });

  ParrotCharacterData copyWith({
    ParrotState? currentState,
    String? speechText,
    double? energyLevel,
    double? attentionLevel,
    int? interactionCount,
    DateTime? lastInteractionTime,
  }) {
    return ParrotCharacterData(
      currentState: currentState ?? this.currentState,
      speechText: speechText ?? this.speechText,
      energyLevel: energyLevel ?? this.energyLevel,
      attentionLevel: attentionLevel ?? this.attentionLevel,
      interactionCount: interactionCount ?? this.interactionCount,
      lastInteractionTime: lastInteractionTime ?? this.lastInteractionTime,
    );
  }

  factory ParrotCharacterData.initial() => ParrotCharacterData(
        lastInteractionTime: DateTime.now(),
      );

  bool get isTired => energyLevel < 0.3;
  bool get isExcited => energyLevel > 0.8;
  bool get isBored => attentionLevel < 0.2 && 
      DateTime.now().difference(lastInteractionTime).inMinutes > 5;

  @override
  List<Object?> get props => [
        currentState,
        speechText,
        energyLevel,
        attentionLevel,
        interactionCount,
        lastInteractionTime,
      ];
}