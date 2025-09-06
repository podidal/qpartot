// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'training_session.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class SessionPhraseStatsAdapter extends TypeAdapter<SessionPhraseStats> {
  @override
  final int typeId = 1;

  @override
  SessionPhraseStats read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return SessionPhraseStats(
      repetitions: fields[0] as int,
      totalPlayTime: fields[1] as Duration,
      skipCount: fields[2] as int,
    );
  }

  @override
  void write(BinaryWriter writer, SessionPhraseStats obj) {
    writer
      ..writeByte(3)
      ..writeByte(0)
      ..write(obj.repetitions)
      ..writeByte(1)
      ..write(obj.totalPlayTime)
      ..writeByte(2)
      ..write(obj.skipCount);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SessionPhraseStatsAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class TrainingSessionAdapter extends TypeAdapter<TrainingSession> {
  @override
  final int typeId = 2;

  @override
  TrainingSession read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return TrainingSession(
      id: fields[0] as String,
      startTime: fields[1] as DateTime,
      endTime: fields[2] as DateTime?,
      totalDuration: fields[3] as Duration,
      totalRepetitions: fields[4] as int,
      phrasesUsed: (fields[5] as List).cast<String>(),
      mode: fields[6] as TrainingMode,
      phraseStats: (fields[7] as Map).cast<String, SessionPhraseStats>(),
    );
  }

  @override
  void write(BinaryWriter writer, TrainingSession obj) {
    writer
      ..writeByte(8)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.startTime)
      ..writeByte(2)
      ..write(obj.endTime)
      ..writeByte(3)
      ..write(obj.totalDuration)
      ..writeByte(4)
      ..write(obj.totalRepetitions)
      ..writeByte(5)
      ..write(obj.phrasesUsed)
      ..writeByte(6)
      ..write(obj.mode)
      ..writeByte(7)
      ..write(obj.phraseStats);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is TrainingSessionAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
