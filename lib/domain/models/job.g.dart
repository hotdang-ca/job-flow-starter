// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'job.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class JobScheduleAdapter extends TypeAdapter<JobSchedule> {
  @override
  final int typeId = 3;

  @override
  JobSchedule read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return JobSchedule(
      date: fields[0] as DateTime,
      tech: fields[1] as String,
      time: fields[2] as String,
    );
  }

  @override
  void write(BinaryWriter writer, JobSchedule obj) {
    writer
      ..writeByte(3)
      ..writeByte(0)
      ..write(obj.date)
      ..writeByte(1)
      ..write(obj.tech)
      ..writeByte(2)
      ..write(obj.time);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is JobScheduleAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class JobAdapter extends TypeAdapter<Job> {
  @override
  final int typeId = 4;

  @override
  Job read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return Job(
      id: fields[0] as String,
      customer: fields[1] as Customer,
      status: fields[2] as String,
      description: fields[3] as String,
      photos: (fields[4] as List).cast<String>(),
      quote: fields[5] as Quote?,
      schedule: fields[6] as JobSchedule?,
      notes: (fields[7] as List).cast<String>(),
      materialsUsed: (fields[8] as List).cast<String>(),
      invoiceSent: fields[9] as bool,
      paid: fields[10] as bool,
      createdAt: fields[11] as DateTime,
    );
  }

  @override
  void write(BinaryWriter writer, Job obj) {
    writer
      ..writeByte(12)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.customer)
      ..writeByte(2)
      ..write(obj.status)
      ..writeByte(3)
      ..write(obj.description)
      ..writeByte(4)
      ..write(obj.photos)
      ..writeByte(5)
      ..write(obj.quote)
      ..writeByte(6)
      ..write(obj.schedule)
      ..writeByte(7)
      ..write(obj.notes)
      ..writeByte(8)
      ..write(obj.materialsUsed)
      ..writeByte(9)
      ..write(obj.invoiceSent)
      ..writeByte(10)
      ..write(obj.paid)
      ..writeByte(11)
      ..write(obj.createdAt);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is JobAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
