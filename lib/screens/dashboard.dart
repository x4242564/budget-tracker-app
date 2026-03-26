import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/budget_provider.dart';
import '../widgets/add_expense_form.dart';
import '../widgets/goal_card.dart';
import '../widgets/add_goal_form.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final budgetData = context.watch<BudgetProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Budget Dashboard'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        elevation: 2,
        actions: [
          if (budgetData.selectedDateRange != null)
            IconButton(
              icon: const Icon(Icons.clear),
              tooltip: 'Clear Filter',
              onPressed: () => context.read<BudgetProvider>().clearDateRange(),
            ),
          IconButton(
            icon: const Icon(Icons.date_range),
            tooltip: 'Filter by Date',
            onPressed: () async {
              final pickedRange = await showDateRangePicker(
                context: context,
                firstDate: DateTime(DateTime.now().year - 5),
                lastDate: DateTime.now(),
                initialDateRange: budgetData.selectedDateRange,
              );
              
              if (pickedRange != null) {
                await Future.delayed(const Duration(seconds: 1));
                if (context.mounted){
                  context.read<BudgetProvider>().setDateRange(pickedRange);
                }
              }
            },
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (budgetData.isLoadingGoals)
              const Center(child: CircularProgressIndicator())
            else if (budgetData.goals.isNotEmpty)
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Savings Goals',
                        style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                      ),
                      IconButton(
                        icon: const Icon(Icons.add_circle_outline),
                        color: Theme.of(context).colorScheme.primary,
                        tooltip: 'Add New Goal',
                        onPressed: () {
                          showModalBottomSheet(
                            context: context,
                            isScrollControlled: true,
                            builder: (ctx) => const AddGoalForm(),
                          );
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  SizedBox(
                    height: 140, // Locks the height so it only scrolls horizontally
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      itemCount: budgetData.goals.length,
                      itemBuilder: (context, index) {
                        return GoalCard(goal: budgetData.goals[index]);
                      },
                    ),
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            Card(
              elevation: 4,
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  children: [
                    const Text(
                      'Total Expenses',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '\$${budgetData.totalExpenses.toStringAsFixed(2)}',
                      style: const TextStyle(
                        fontSize: 36, 
                        color: Colors.redAccent,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            const Text(
              'Recent Expenses',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Expanded(
              // check if loading
              child: budgetData.isLoading
                  ? const Center(child: CircularProgressIndicator())
                : budgetData.filteredExpenses.isEmpty //if not loading, check if empty
                  ? const Center(
                      child: Text(
                        'No expenses found for this period.',
                        style: TextStyle(color: Colors.grey, fontSize: 16),
                      ),
                    )
                  : ListView.builder( // if not empty, show expenses list
                      itemCount: budgetData.filteredExpenses.length,
                      itemBuilder: (context, index) {
                        final expense = budgetData.filteredExpenses[index];
                        
                        return Dismissible(
                          // key identifies exactly which item in the list is moving
                          key: ValueKey(expense.id),
                          
                          direction: DismissDirection.endToStart,
                          
                          background: Container(
                            color: Colors.red.shade400,
                            alignment: Alignment.centerRight,
                            padding: const EdgeInsets.only(right: 20),
                            margin: const EdgeInsets.symmetric(vertical: 4),
                            child: const Icon(Icons.delete, color: Colors.white, size: 30),
                          ),
                          
                          // The action when the swipe finishes
                          onDismissed: (direction) {
                            context.read<BudgetProvider>().removeExpense(expense);
                            
                            // tiny popup confirming the deletion
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text('${expense.title} deleted.'),
                                duration: const Duration(seconds: 2),
                              ),
                            );
                          },
                          child: Card(
                            margin: const EdgeInsets.symmetric(vertical: 4),
                            child: ListTile(
                              leading: CircleAvatar(
                                backgroundColor: Colors.red.shade100,
                                child: const Icon(Icons.attach_money, color: Colors.red),
                              ),
                              title: Text(expense.title),
                              subtitle: Text('${expense.category} ${expense.date.month}/${expense.date.day}/${expense.date.year}'),
                              trailing: Text(
                                '\$${expense.amount.toStringAsFixed(2)}',
                                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          showModalBottomSheet(
            context: context,
            isScrollControlled: true,
            builder: (ctx) => const AddExpenseForm(),
          );
        },
        tooltip: 'Add Expense',
        child: const Icon(Icons.add),
      ),
    );
  }
}