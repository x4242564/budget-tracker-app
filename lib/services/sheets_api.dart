// lib/services/sheets_api.dart

import 'dart:developer';

import 'package:gsheets/gsheets.dart';
import '../models/expense.dart';
import '../models/goal.dart';
import 'secrets.dart'; // Imports your local, hidden keys!

class SheetsAPI {
  // initialize GSheets
  static final _gsheets = GSheets(Secrets.serviceAccountJson);
  static Worksheet? _expenseSheet;
  static Worksheet? _goalsSheet;

  // initialize the connection
  static Future<void> init() async {
    try {
      // Connect using the hidden Spreadsheet ID
      final spreadsheet = await _gsheets.spreadsheet(Secrets.spreadsheetId);
      _expenseSheet = spreadsheet.worksheetByTitle('expenses');
      _goalsSheet = spreadsheet.worksheetByTitle('goals');
    } catch (e) {
      log('Error initializing Google Sheets: $e');
    }
  }

  // Fetch all existing rows and convert them back to Expense objects
  static Future<List<Expense>> fetchExpenses() async {
    if (_expenseSheet == null) return [];

    try {
      final rows = await _expenseSheet!.values.allRows();
      if (rows.isEmpty || rows.length == 1) return [];

      List<Expense> loadedExpenses = [];

      for (int i = 1; i < rows.length; i++) {
        final row = rows[i];
        if (row.isEmpty || row[0].isEmpty) continue; 

        try {
          String rawAmount = row[3].replaceAll('\$', '').replaceAll(',', '').trim();
          String rawDate = row[4].split(' ')[0]; 
          
          loadedExpenses.add(
            Expense(
              id: row[0], 
              category: row[1], 
              title: row[2], 
              amount: double.tryParse(rawAmount) ?? 0.0,
              date: DateTime.parse(rawDate), 
            )
          );
        } catch (e) {
          log('ERROR PARSING ROW ${i + 1}');
          log('Row Data: $row');
          log('Specific Error: $e');
        }
      }
      return loadedExpenses;
    } catch (e) {
      log('Critical error fetching from Google Sheets: $e');
      return [];
    }
  }

  static Future<List<Goal>> fetchGoals() async {
    if (_goalsSheet == null) return [];

    try {
      final rows = await _goalsSheet!.values.allRows();
      if (rows.isEmpty || rows.length == 1) return [];

      List<Goal> loadedGoals = [];

      for (int i = 1; i < rows.length; i++) {
        final row = rows[i];
        if (row.isEmpty || row[0].isEmpty) continue; 

        try {
          String rawTarget = row[2].replaceAll('\$', '').replaceAll(',', '').trim();
          String rawCurrent = row[3].replaceAll('\$', '').replaceAll(',', '').trim();
          String rawDate = row[4].split(' ')[0]; 
          
          loadedGoals.add(
            Goal(
              id: row[0], 
              title: row[1], 
              targetAmount: double.tryParse(rawTarget) ?? 0.0,
              currentAmount: double.tryParse(rawCurrent) ?? 0.0,
              deadline: DateTime.parse(rawDate), 
            )
          );
        } catch (e) {
          log('ERROR PARSING GOAL ROW ${i + 1}');
          log('Row Data: $row');
        }
      }
      return loadedGoals;
    } catch (e) {
      log('Critical error fetching Goals: $e');
      return [];
    }
  }

  static Future<bool> insertGoal(Goal goal) async {
    if (_goalsSheet == null) return false;

    try {
      await _goalsSheet!.values.map.appendRow({
        'id': goal.id,
        'title': goal.title,
        'targetAmount': goal.targetAmount,
        'currentAmount': goal.currentAmount,
        'deadline': goal.deadline.toIso8601String(),
      });
      return true;
    } catch (e) {
      log('Error saving Goal: $e');
      return false;
    }
  }

// Find a goal by ID and update ONLY its current amount
  static Future<bool> updateGoalAmount(String id, double newAmount) async {
    if (_goalsSheet == null) return false;

    try {
      // find the row index
      final ids = await _goalsSheet!.values.column(1);
      final rowIndex = ids.indexOf(id) + 1; 

      if (rowIndex > 1) {
        // insert the new value exactly into currentAmount column of that row
        return await _goalsSheet!.values.insertValue(
          newAmount, 
          column: 4, 
          row: rowIndex
        );
      }
      return false;
    } catch (e) {
      log('Error updating Google Sheets: $e');
      return false;
    }
  }

  // Insert a new row
  static Future<bool> insertExpense(Expense expense) async {
    if (_expenseSheet == null) return false;

    try {
      await _expenseSheet!.values.map.appendRow({
        'id': expense.id,
        'category': expense.category,
        'title': expense.title,
        'amount': expense.amount,
        'date': expense.date.toIso8601String(),
      });
      return true;
    } catch (e) {
      log('Error saving to Google Sheets: $e');
      return false;
    }
  }

  // Find an expense by its ID and delete the entire row
  static Future<bool> deleteExpense(String id) async {
    if (_expenseSheet == null) return false;

    try {
      final ids = await _expenseSheet!.values.column(1);
      final rowIndex = ids.indexOf(id) + 1; 

      if (rowIndex > 1) {
        return await _expenseSheet!.deleteRow(rowIndex);
      }
      return false;
    } catch (e) {
      log('Error deleting from Google Sheets: $e');
      return false;
    }
  }
}