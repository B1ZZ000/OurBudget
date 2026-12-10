import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import '../utils/category_icons.dart';
import 'empty_state.dart';
import 'month_selector.dart';
import 'stat_card.dart';

class StatisticsPage extends StatelessWidget {
  const StatisticsPage({
    super.key,
    required this.monthLabel,
    required this.onPreviousMonth,
    required this.onNextMonth,
    required this.total,
    required this.incomeTotal,
    required this.balance,
    required this.firstName,
    required this.secondName,
    required this.myIncome,
    required this.partnerIncome,
    required this.mine,
    required this.partner,
    required this.categoryTotals,
    required this.hasExpenses,
    required this.money,
  });

  final String monthLabel;
  final VoidCallback onPreviousMonth;
  final VoidCallback onNextMonth;
  final double total;
  final double incomeTotal;
  final double balance;
  final String firstName;
  final String secondName;
  final double myIncome;
  final double partnerIncome;
  final double mine;
  final double partner;
  final Map<String, double> categoryTotals;
  final bool hasExpenses;
  final String Function(num) money;

  @override
  Widget build(BuildContext context) {
    final maxExpense = total == 0 ? 1.0 : total;
    final maxBalance = [
      myIncome.abs(),
      partnerIncome.abs(),
    ].reduce((a, b) => a > b ? a : b);

    final maxIncome = maxBalance == 0 ? 1.0 : maxBalance;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        MonthSelector(
          monthLabel: monthLabel,
          onPrevious: onPreviousMonth,
          onNext: onNextMonth,
        ),
        const SizedBox(height: 22),
        StatCard(
          'Доходы за месяц',
          money(incomeTotal),
          'Все поступления за выбранный месяц',
          Icons.trending_up,
        ),
        const SizedBox(height: 12),
        StatCard(
          'Расходы за месяц',
          money(total),
          'Все расходы за выбранный месяц',
          Icons.trending_down,
        ),
        const SizedBox(height: 12),
        StatCard(
          'Общий баланс',
          money(balance),
          balance >= 0
              ? 'Доходы превышают расходы'
              : 'Расходы превышают доходы',
          Icons.account_balance_wallet_outlined,
        ),
        const SizedBox(height: 24),
        _sectionHeading('Баланс участников'),
        _comparisonBar(firstName, myIncome, maxIncome, AppColors.gold),
        const SizedBox(height: 12),
        _comparisonBar(secondName, partnerIncome, maxIncome, AppColors.green),
        const SizedBox(height: 24),
        _sectionHeading('Расходы по участникам'),
        _comparisonBar(firstName, mine, maxExpense, AppColors.gold),
        const SizedBox(height: 12),
        _comparisonBar(secondName, partner, maxExpense, AppColors.green),
        const SizedBox(height: 24),
        _sectionHeading('Расходы по категориям'),
        if (!hasExpenses)
          const EmptyState(
            message: 'Пока недостаточно данных для статистики',
          )
        else
          ...categoryTotals.entries.map(
            (entry) => _categoryRow(entry.key, entry.value),
          ),
      ],
    );
  }

  Widget _sectionHeading(String title) {
    return Row(
      children: [
        Text(
          title,
          style: TextStyle(
            color: AppColors.text,
            fontSize: 16,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }

  Widget _comparisonBar(
    String label,
    double value,
    double maxValue,
    Color color,
  ) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: AppColors.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                label,
                style: TextStyle(color: AppColors.text, fontSize: 13),
              ),
              const Spacer(),
              Text(
                money(value),
                style: TextStyle(
                  color: AppColors.text,
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: LinearProgressIndicator(
              value: (value.abs() / maxValue).clamp(0.0, 1.0),
              minHeight: 7,
              backgroundColor: AppColors.line,
              valueColor: AlwaysStoppedAnimation<Color>(
                value < 0 ? AppColors.red : color,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _categoryRow(String category, double value) {
    final share = total == 0 ? 0 : value / total * 100;

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.line),
      ),
      child: Row(
        children: [
          Icon(categoryIcon(category), color: AppColors.gold, size: 18),
          const SizedBox(width: 11),
          Expanded(
            child: Text(category, style: const TextStyle(fontSize: 13)),
          ),
          Text(
            '${share.toStringAsFixed(0)}%',
            style: TextStyle(color: AppColors.muted, fontSize: 11),
          ),
          const SizedBox(width: 14),
          Text(
            money(value),
            style: TextStyle(
              color: AppColors.text,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
