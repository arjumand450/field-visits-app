import 'dart:io';
import 'package:hive/hive.dart';
import 'package:field_visits_app/models/household.dart';
import 'package:field_visits_app/models/visit.dart';
import 'package:field_visits_app/sample_data.dart';

Future<void> main() async {
  Hive.init(Directory('hive_data').absolute.path);
  Hive.registerAdapter(HouseholdAdapter());
  Hive.registerAdapter(VisitAdapter());
  final households = await Hive.openBox<Household>('households');
  final visits = await Hive.openBox<Visit>('visits');
  await populateSampleData(households, visits);
  print('Households: ${households.length}');
  print('Visits: ${visits.length}');
  await Hive.close();
}