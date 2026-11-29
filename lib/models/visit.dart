import 'package:hive/hive.dart';

part 'visit.g.dart';

@HiveType(typeId: 1)
class Visit extends HiveObject {
  @HiveField(0)
  final String id;
  @HiveField(1)
  final String householdId;
  @HiveField(2)
  final DateTime visitDate;
  @HiveField(3)
  final String notes;
  @HiveField(4)
  final bool synced;

  Visit({
    required this.id,
    required this.householdId,
    required this.visitDate,
    required this.notes,
    this.synced = false,
  });
}