// the BRAIN

import 'package:expense_track/services/sheets_api.dart';
import 'package:flutter/material.dart';
import '../models/expense.dart';
import '../models/goal.dart';

class BudgetProvider extends ChangeNotifier {

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  bool _isLoadingGoals = false;
  bool get isLoadingGoals => _isLoadingGoals;

  final List<Expense> _expenses = [];
  final List<Goal> _goals = [];
  List<Goal> get goals => _goals;

  final List<String> _categories = ['Groceries', 'Clothes', 'Leisure'];
  List<String> get categories => _categories;

  void addCategory(String newCategory) {
    if (!_categories.contains(newCategory)) {
      _categories.add(newCategory);
      notifyListeners();
    }
  }

  Future<void> loadExpenses() async {
    _isLoading = true;
    notifyListeners(); // show loading spinner

    final fetchedExpenses = await SheetsAPI.fetchExpenses();

    _expenses.clear(); // clear prexisting data
    _expenses.addAll(fetchedExpenses);

    for (var expense in fetchedExpenses) {
      if (!_categories.contains(expense.category)) {
        _categories.add(expense.category);
      }
    }

    _isLoading = false;
    notifyListeners(); // hide loading spinner
  }

  DateTimeRange? _selectedDateRange;
  DateTimeRange? get selectedDateRange => _selectedDateRange;

  List<Expense> get filteredExpenses {
      if (_selectedDateRange == null) {
        return _expenses; // Return everything if no filter is active
      }
      return _expenses.where((expense) {
        final start = _selectedDateRange!.start;
        // Adjust the end date to 11:59 PM so it includes the entire final day
        final end = DateTime(
          _selectedDateRange!.end.year, 
          _selectedDateRange!.end.month, 
          _selectedDateRange!.end.day, 
          23, 59, 59
        );
        return expense.date.isAfter(start.subtract(const Duration(seconds: 1))) && 
              expense.date.isBefore(end.add(const Duration(seconds: 1)));
      }).toList();
    }

  // helper for calculating total expenses
  double get totalExpenses {
    return filteredExpenses.fold(0.0, (sum, item) => sum + item.amount);
  }

  void setDateRange(DateTimeRange range){
    _selectedDateRange = range;
    notifyListeners();
  }

  void clearDateRange(){
    _selectedDateRange = null;
    notifyListeners();
  }

  // add a new expense
  void addExpense(Expense expense) {
    _expenses.add(expense);
    notifyListeners(); // updates the ui once data changes

    // send new data to google sheets
    SheetsAPI.insertExpense(expense);
  }

  void removeExpense(Expense expense) {
    // remove from the local list
    _expenses.removeWhere((item) => item.id == expense.id);
    notifyListeners(); 

    // delete from gsheets in the background
    SheetsAPI.deleteExpense(expense.id);
  }

  Future<void> loadGoals() async {
    _isLoadingGoals = true;
    notifyListeners();

    final fetchedGoals = await SheetsAPI.fetchGoals();

    _goals.clear();
    _goals.addAll(fetchedGoals);

    _isLoadingGoals = false;
    notifyListeners();
  }

  // add a new goal
  void addNewGoal(Goal goal) {
    _goals.add(goal);
    notifyListeners();

    SheetsAPI.insertGoal(goal);
  }

  void addFundsToGoal(String goalId, double amountToAdd) {
    // find exact goal
    final goalIndex = _goals.indexWhere((g) => g.id == goalId);
    
    if (goalIndex >= 0) {
      // increase the current amount
      _goals[goalIndex].currentAmount += amountToAdd;
      
      notifyListeners();

      SheetsAPI.updateGoalAmount(goalId, _goals[goalIndex].currentAmount);
    }
  }
}