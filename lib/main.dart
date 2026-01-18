import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:google_fonts/google_fonts.dart';
import 'domain/models/customer.dart';
import 'domain/models/job.dart';
import 'domain/models/quote.dart';
import 'router.dart';

void main() async {
  // Ensure Flutter binding is initialized
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Hive
  await Hive.initFlutter();

  // Register Adapters
  Hive.registerAdapter(CustomerAdapter());
  Hive.registerAdapter(QuoteItemAdapter());
  Hive.registerAdapter(QuoteAdapter());
  Hive.registerAdapter(JobScheduleAdapter());
  Hive.registerAdapter(JobAdapter());

  // Run App
  runApp(const ProviderScope(child: JobFlowApp()));
}

class JobFlowApp extends StatelessWidget {
  const JobFlowApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Job Flow',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF005b96), // St. James Trades Blue (Mock)
          secondary: const Color(0xFFb3cde0),
        ),
        useMaterial3: true,
        textTheme: GoogleFonts.interTextTheme(),
        appBarTheme: const AppBarTheme(centerTitle: true, elevation: 0),
      ),
      routerConfig: router,
    );
  }
}
