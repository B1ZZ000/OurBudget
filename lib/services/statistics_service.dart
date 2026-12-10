import '../models/financial_operation.dart';

class StatisticsService {
  List<Expense> visibleExpenses(
    List<Expense> expenses,
    DateTime month,
  ) {
    final result = expenses
        .where(
          (expense) =>
              expense.date.year == month.year &&
              expense.date.month == month.month,
        )
        .toList();

    result.sort((a, b) => b.date.compareTo(a.date));

    return result;
  }

  List<Income> visibleIncomes(
    List<Income> incomes,
    DateTime month,
  ) {
    final result = incomes
        .where(
          (income) =>
              income.date.year == month.year &&
              income.date.month == month.month,
        )
        .toList();

    result.sort((a, b) => b.date.compareTo(a.date));

    return result;
  }

  List<Transfer> visibleTransfers(
    List<Transfer> transfers,
    DateTime month,
  ) {
    final result = transfers
        .where(
          (transfer) =>
              transfer.date.year == month.year &&
              transfer.date.month == month.month,
        )
        .toList();

    result.sort((a, b) => b.date.compareTo(a.date));

    return result;
  }

  double totalExpenses(List<Expense> expenses) {
    return expenses.fold(0, (sum, expense) => sum + expense.amount);
  }

  double totalIncome(List<Income> incomes) {
    return incomes.fold(0, (sum, income) => sum + income.amount);
  }

  double expensesByOwner(List<Expense> expenses, String? ownerId) {
    return expenses
        .where((expense) => expense.ownerId == ownerId)
        .fold(0, (sum, expense) => sum + expense.amount);
  }

  List<Expense> filterExpensesByOwner(
    List<Expense> expenses,
    String? ownerId,
  ) {
    if (ownerId == null) {
      return expenses;
    }

    return expenses.where((expense) => expense.ownerId == ownerId).toList();
  }

  double incomeByOwner(List<Income> incomes, String? ownerId) {
    return incomes
        .where((income) => income.ownerId == ownerId)
        .fold(0, (sum, income) => sum + income.amount);
  }

  double balanceByOwner({
    required List<Income> incomes,
    required List<Transfer> transfers,
    required String? ownerId,
  }) {
    final income = incomeByOwner(incomes, ownerId);

    final incoming = transfers
        .where((transfer) => transfer.toOwnerId == ownerId)
        .fold(0.0, (sum, transfer) => sum + transfer.amount);

    final outgoing = transfers
        .where((transfer) => transfer.fromOwnerId == ownerId)
        .fold(0.0, (sum, transfer) => sum + transfer.amount);

    return income + incoming - outgoing;
  }

  Map<String, double> categoryTotals(List<Expense> expenses) {
    final result = <String, double>{};

    for (final expense in expenses) {
      result[expense.category] =
          (result[expense.category] ?? 0) + expense.amount;
    }

    return result;
  }
}
