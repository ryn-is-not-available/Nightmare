// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'story_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class StoryModelAdapter extends TypeAdapter<StoryModel> {
  @override
  final int typeId = 0;

  @override
  StoryModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return StoryModel(
      id: fields[0] as String,
      title: fields[1] as String,
      subtitle: fields[2] as String,
      teaser: fields[3] as String,
      bodyText: fields[4] as String,
      audioUrl: fields[5] as String,
      isMorningStory: fields[6] as bool,
      date: fields[7] as String,
      readTimeMinutes: fields[8] as int,
      localAudioPath: fields[9] as String?,
      isAudioDownloaded: fields[10] as bool,
      author: fields[11] as String,
    );
  }

  @override
  void write(BinaryWriter writer, StoryModel obj) {
    writer
      ..writeByte(12)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.title)
      ..writeByte(2)
      ..write(obj.subtitle)
      ..writeByte(3)
      ..write(obj.teaser)
      ..writeByte(4)
      ..write(obj.bodyText)
      ..writeByte(5)
      ..write(obj.audioUrl)
      ..writeByte(6)
      ..write(obj.isMorningStory)
      ..writeByte(7)
      ..write(obj.date)
      ..writeByte(8)
      ..write(obj.readTimeMinutes)
      ..writeByte(9)
      ..write(obj.localAudioPath)
      ..writeByte(10)
      ..write(obj.isAudioDownloaded)
      ..writeByte(11)
      ..write(obj.author);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is StoryModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
