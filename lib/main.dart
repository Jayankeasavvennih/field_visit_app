import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'database/database_helper.dart';
import 'providers/visit_provider.dart';
import 'repositories/sqlite_visit_repository.dart';
import 'screens/today_visits_screen.dart';
import 'services/sync_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final repository = SqliteVisitRepository(DatabaseHelper.instance);
  final provider = VisitProvider(repository, SyncService(repository));
  runApp(FieldVisitApp(provider: provider));
  provider.initialize();
}

class FieldVisitApp extends StatelessWidget {
  const FieldVisitApp({super.key, required this.provider});
  final VisitProvider provider;

  @override
  Widget build(BuildContext context) => ChangeNotifierProvider.value(
        value: provider,
        child: MaterialApp(
          title: 'Field Visits',
          debugShowCheckedModeBanner: false,
          theme: ThemeData(
            colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF176B5B)),
            useMaterial3: true,
            inputDecorationTheme: const InputDecorationTheme(filled: true),
            cardTheme: const CardThemeData(elevation: 0, shape: RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(16)))),
          ),
          home: const TodayVisitsScreen(),
        ),
      );
}
