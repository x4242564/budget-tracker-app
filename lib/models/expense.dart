class Expense {
  final String id;
  final String title;
  final double amount;
  final DateTime date;
  final String category;

  Expense({
    required this.id,
    required this.title,
    required this.amount,
    required this.date,
    required this.category,
  });

  // converts our Expense object into a simple map/dictionary.
  // crucial for exporting data to sheets
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'amount': amount,
      'date': '${date.year}-${date.month}-${date.day}',
      'category': category,
    };
  }
}