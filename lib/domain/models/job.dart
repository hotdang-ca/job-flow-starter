import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:hive/hive.dart';
import 'customer.dart';
import 'quote.dart';

part 'job.g.dart';

@HiveType(typeId: 3)
class JobSchedule {
  @HiveField(0)
  final DateTime date;

  @HiveField(1)
  final String tech;

  @HiveField(2)
  final String time;

  JobSchedule({required this.date, required this.tech, required this.time});
}

@HiveType(typeId: 4)
class Job {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final Customer customer;

  @HiveField(2)
  final String status; // 'lead', 'quoted', 'scheduled', 'complete', 'paid'

  @HiveField(3)
  final String description;

  @HiveField(4)
  final List<String> photos;

  @HiveField(5)
  final Quote? quote;

  @HiveField(6)
  final JobSchedule? schedule;

  @HiveField(7)
  final List<String> notes;

  @HiveField(8)
  final List<String> materialsUsed;

  @HiveField(9)
  final bool invoiceSent;

  @HiveField(10)
  final bool paid;

  @HiveField(11)
  final DateTime createdAt;

  Job({
    required this.id,
    required this.customer,
    required this.status,
    required this.description,
    required this.photos,
    this.quote,
    this.schedule,
    required this.notes,
    required this.materialsUsed,
    required this.invoiceSent,
    required this.paid,
    required this.createdAt,
  });

  Job copyWith({
    String? id,
    Customer? customer,
    String? status,
    String? description,
    List<String>? photos,
    Quote? quote,
    JobSchedule? schedule,
    List<String>? notes,
    List<String>? materialsUsed,
    bool? invoiceSent,
    bool? paid,
    DateTime? createdAt,
  }) {
    return Job(
      id: id ?? this.id,
      customer: customer ?? this.customer,
      status: status ?? this.status,
      description: description ?? this.description,
      photos: photos ?? this.photos,
      quote: quote ?? this.quote,
      schedule: schedule ?? this.schedule,
      notes: notes ?? this.notes,
      materialsUsed: materialsUsed ?? this.materialsUsed,
      invoiceSent: invoiceSent ?? this.invoiceSent,
      paid: paid ?? this.paid,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
