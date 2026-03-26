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
    this.currentAmount = 0.0,
    required this.deadline,
  });

  // helper to figure out progression precentage
  double get progressPercentage {
    if (targetAmount == 0) return 0;
    return (currentAmount / targetAmount).clamp(0.0, 1.0);
  }
}