import 'package:hive/hive.dart';

part 'household.g.dart';

@HiveType(typeId: 0)
class Household extends HiveObject {
  @HiveField(0)
  final String id;
  @HiveField(1)
  final String headName;
  @HiveField(2)
  final String village;
  @HiveField(3)
  final int memberCount;
  @HiveField(4)
  final String phone;
  @HiveField(5)
  final DateTime createdAt;

  Household({
    required this.id,
    required this.headName,
    required this.village,
    required this.memberCount,
    required this.phone,
    required this.createdAt,
  });
}