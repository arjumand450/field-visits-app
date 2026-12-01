import 'package:flutter/foundation.dart';
import 'package:hive/hive.dart';
import '../models/household.dart';
import '../models/visit.dart';
import '../models/photo.dart';

class HouseholdRepository extends ChangeNotifier {
  final Box<Household> _households;
  final Box<Visit> _visits;
  final Box<Photo> _photos;

  HouseholdRepository(this._households, this._visits, this._photos);

  List<Household> get households => _households.values.toList();

  List<Visit> visitsFor(String householdId) {
    final list =
        _visits.values.where((v) => v.householdId == householdId).toList();
    list.sort((a, b) => b.visitDate.compareTo(a.visitDate));
    return list;
  }

  String _newId(String prefix) =>
      '$prefix${DateTime.now().microsecondsSinceEpoch}';

  Future<void> saveHousehold({
    Household? existing,
    required String headName,
    required String village,
    required int memberCount,
    required String phone,
  }) async {
    final id = existing?.id ?? _newId('H');
    await _households.put(
      id,
      Household(
        id: id,
        headName: headName,
        village: village,
        memberCount: memberCount,
        phone: phone,
        createdAt: existing?.createdAt ?? DateTime.now(),
      ),
    );
    notifyListeners(); 
  }

  Future<void> addVisit({
    required String householdId,
    required String notes,
    String? photoPath,
  }) async {
    final vid = _newId('V');
    await _visits.put(
      vid,
      Visit(
        id: vid,
        householdId: householdId,
        visitDate: DateTime.now(),
        notes: notes,
        photoPath: photoPath,
      ),
    );
    if (photoPath != null) {
      final pid = _newId('P');
      await _photos.put(
        pid,
        Photo(id: pid, visitId: vid, filePath: photoPath, takenAt: DateTime.now()),
      );
    }
    notifyListeners();
  }
}