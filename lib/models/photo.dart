import 'package:hive/hive.dart';

part 'photo.g.dart';

@HiveType(typeId: 2)
class Photo extends HiveObject {
  @HiveField(0)
  final String id;
  @HiveField(1)
  final String visitId;
  @HiveField(2)
  final String filePath;
  @HiveField(3)
  final DateTime takenAt;

  Photo({
    required this.id,
    required this.visitId,
    required this.filePath,
    required this.takenAt,
  });
}