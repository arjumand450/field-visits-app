import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'models/household.dart';
import 'models/visit.dart';
import 'models/photo.dart';
import 'sample_data.dart';
import 'pages/splash_page.dart';
import 'package:provider/provider.dart';
import 'repositories/household_repository.dart';
import 'services/sync_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Hive.initFlutter();
  Hive.registerAdapter(HouseholdAdapter());
  Hive.registerAdapter(VisitAdapter());
  Hive.registerAdapter(PhotoAdapter());
  final households = await Hive.openBox<Household>('households');
  final visits = await Hive.openBox<Visit>('visits');
  final photos = await Hive.openBox<Photo>('photos');
  await populateSampleData(households, visits);

  final syncService = SyncService(visits);
  syncService.start(); 

  runApp(MyApp(
    repository: HouseholdRepository(households, visits, photos),
    syncService: syncService,
  ));
}

class MyApp extends StatelessWidget {
  final HouseholdRepository repository;
  final SyncService syncService;
  const MyApp({super.key, required this.repository, required this.syncService});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: repository),
        ChangeNotifierProvider.value(value: syncService),
      ],
      child: MaterialApp(
        title: 'Field Visits',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
          useMaterial3: true,
        ),
        home: const SplashPage(),
      ),
    );
  }
}