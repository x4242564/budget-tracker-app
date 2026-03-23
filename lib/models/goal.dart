// lib/models/goal.dart

class Goal {
  final String id;
  final String title;
  final double targetAmount;
  double currentAmount;
  final DateTime deadline;

  Goal({
    required this.id,
    required this.title,
    required this.targetAmount,
    this.currentAmount = 0.0, // defaults to 0 when a new goal is made
    required this.deadline,
  });

  // get helper to calculate progress as a percentage
  double get progressPercentage {
    if (targetAmount == 0) return 0;
    return currentAmount / targetAmount;
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'targetAmount': targetAmount,
      'currentAmount': currentAmount,
      'deadline': deadline.toIso8601String(),
    };
  }
}