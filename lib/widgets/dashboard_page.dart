import 'package:material_ui/material_ui.dart';

import '../models/financial_operation.dart';
import '../theme/app_colors.dart';
import 'empty_state.dart';
import 'expense_tile.dart';
import 'hero_card.dart';
import 'month_selector.dart';

class DashboardPage extends StatelessWidget {
  const DashboardPage({
    super.key,
    required this.monthLabel,
    required this.onPreviousMonth,
    required this.onNextMonth,
    required this.total,
    required this.firstName,
    required this.firstAmount,
    required this.secondName,
    required this.secondAmount,
    required this.money,
    required this.expenses,
    required this.highlightedOperationId,
    required this.highlightedOperationType,
    required this.highlightedOperationKey,
    required this.participantName,
    required this.dateLabel,
    required this.categoryIcon,
    required this.onEditExpense,
    required this.onDeleteExpense,
    required this.onViewAll,
  });

  final String monthLabel;
  final VoidCallback onPreviousMonth;
  final VoidCallback onNextMonth;

  final double total;
  final String firstName;
  final double firstAmount;
  final String secondName;
  final double secondAmount;
  final String Function(num) money;

  final List<Expense> expenses;
  final String? highlightedOperationId;
  final String? highlightedOperationType;
  final Key? highlightedOperationKey;

  final String Function(String?, String) participantName;
  final String Function(DateTime) dateLabel;
  final IconData Function(String) categoryIcon;

  final void Function(Expense) onEditExpense;
  final void Function(Expense) onDeleteExpense;
  final VoidCallback onViewAll;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        MonthSelector(
          monthLabel: monthLabel,
          onPrevious: onPreviousMonth,
          onNext: onNextMonth,
        ),
        const SizedBox(height: 22),
        HeroCard(
          total: total,
          firstName: firstName,
          firstAmount: firstAmount,
          secondName: secondName,
          secondAmount: secondAmount,
          money: money,
        ),
        const SizedBox(height: 22),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Последние операции',
              style: TextStyle(
                color: AppColors.text,
                fontSize: 17,
                fontWeight: FontWeight.w700,
              ),
            ),
            TextButton(
              onPressed: onViewAll,
              child: Text(
                'Все операции',
                style: TextStyle(color: AppColors.gold),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        if (expenses.isEmpty)
          const EmptyState(
            message: 'За этот месяц расходов пока нет',
          )
        else
          ...expenses.take(5).map(
                (expense) => ExpenseTile(
                  expense: expense,
                  isHighlighted: highlightedOperationId == expense.id &&
                      highlightedOperationType == 'expense',
                  highlightedKey: highlightedOperationKey,
                  participant: participantName(
                    expense.ownerId,
                    expense.owner,
                  ),
                  date: dateLabel(expense.date),
                  amount: money(expense.amount),
                  icon: categoryIcon(expense.category),
                  onEdit: () => onEditExpense(expense),
                  onDelete: () => onDeleteExpense(expense),
                ),
              ),
      ],
    );
  }
}
