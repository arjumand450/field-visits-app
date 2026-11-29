import 'package:hive/hive.dart';
import 'models/household.dart';
import 'models/visit.dart';

const _heads = [
  ['Muhammad Aslam', 'Chak 12'],
  ['Bashir Ahmed', 'Chak 12'],
  ['Nazia Bibi', 'Dhok Pir'],
  ['Ghulam Rasool', 'Dhok Pir'],
  ['Zainab Khatoon', 'Kot Mela'],
  ['Abdul Majeed', 'Kot Mela'],
  ['Shahida Parveen', 'Basti Noor'],
  ['Liaqat Ali', 'Basti Noor'],
  ['Rukhsana Bibi', 'Chak 7'],
  ['Mushtaq Hussain', 'Chak 7'],
];

const _notes = [
  'Routine checkup, all members healthy',
  'Child vaccination reminder given',
  'Blood pressure checked, advised rest',
  'Water source inspected',
  'Pregnant woman referred to clinic',
];

/// Adds 10 households and 20 visits only if the boxes are empty.
Future<void> populateSampleData(
  Box<Household> households,
  Box<Visit> visits,
) async {
  if (households.isNotEmpty) return;

  final now = DateTime.now();
  for (int i = 0; i < _heads.length; i++) {
    final id = 'H${(i + 1).toString().padLeft(3, '0')}';
    await households.put(
      id,
      Household(
        id: id,
        headName: _heads[i][0],
        village: _heads[i][1],
        memberCount: 3 + (i % 5),
        phone: '0300${1000000 + i * 1111}',
        createdAt: now.subtract(Duration(days: 30 - i)),
      ),
    );
  }

  // 2 visits per household = 20 visits
  int v = 1;
  for (int i = 0; i < _heads.length; i++) {
    final hid = 'H${(i + 1).toString().padLeft(3, '0')}';
    for (int k = 0; k < 2; k++) {
      final vid = 'V${v.toString().padLeft(3, '0')}';
      await visits.put(
        vid,
        Visit(
          id: vid,
          householdId: hid,
          visitDate: now.subtract(Duration(days: (i * 2) + k)),
          notes: _notes[(i + k) % _notes.length],
        ),
      );
      v++;
    }
  }
}