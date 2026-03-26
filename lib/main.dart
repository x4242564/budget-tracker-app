// lib/main.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/budget_provider.dart';
import 'screens/dashboard.dart';
import 'services/sheets_api.dart';

void main() async {

  // wait for full initualization of flutter
  WidgetsFlutterBinding.ensureInitialized();

  // connect to google sheets
  await SheetsAPI.init();

  runApp(
    ChangeNotifierProvider(
      // create provider & immediately run loadexpenses() then loadGoals()
      create: (context) => BudgetProvider()..loadExpenses()..loadGoals(),
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Budget Tracker',
      debugShowCheckedModeBanner: false, // Hides the "DEBUG" banner in the corner
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.green),
        useMaterial3: true,
      ),
      home: const DashboardScreen(), // Point this to your new screen
    );
  }
}