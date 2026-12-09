import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import 'empty_state.dart';
import 'month_selector.dart';
import 'stat_card.dart';

class PlanningPage extends StatelessWidget {
  final String monthLabel;
  final VoidCallback onPreviousMonth;
  final VoidCallback onNextMonth;

  final double monthlyBudget;
  final double actual;
  final double remaining;
  final double plannedCategoryTotal;

  final Map<String, double> plannedCategoryBudgets;
  final Map<String, double> spentByCategory;
  final List<String> categories;

  final bool canEditCategoryBudget;

  final String Function(double) money;
  final IconData Function(String) categoryIcon;

  final VoidCallback onEditMonthlyBudget;
  final ValueChanged<String?> onEditCategoryBudget;

  const PlanningPage({
    super.key,
    required this.monthLabel,
    required this.onPreviousMonth,
    required this.onNextMonth,
    required this.monthlyBudget,
    required this.actual,
    required this.remaining,
    required this.plannedCategoryTotal,
    required this.plannedCategoryBudgets,
    required this.spentByCategory,
    required this.categories,
    required this.canEditCategoryBudget,
    required this.money,
    required this.categoryIcon,
    required this.onEditMonthlyBudget,
    required this.onEditCategoryBudget,
  });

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
        const SizedBox(height: 20),
        StatCard(
          'Бюджет на месяц',
          money(monthlyBudget),
          'Общий план расходов семьи',
          Icons.account_balance_wallet_outlined,
        ),
        const SizedBox(height: 10),
        Align(
          alignment: Alignment.centerRight,
          child: OutlinedButton.icon(
            onPressed: onEditMonthlyBudget,
            icon: const Icon(Icons.edit_outlined, size: 18),
            label: const Text('Изменить бюджет'),
          ),
        ),
        const SizedBox(height: 12),
        StatCard(
          'Фактические расходы',
          money(actual),
          'Все расходы за выбранный месяц',
          Icons.trending_down,
        ),
        const SizedBox(height: 12),
        StatCard(
          remaining >= 0 ? 'Остаток бюджета' : 'Перерасход',
          money(remaining.abs()),
          remaining >= 0
              ? 'Осталось до конца бюджета'
              : 'План превышен на эту сумму',
          remaining >= 0 ? Icons.savings_outlined : Icons.warning_amber_rounded,
        ),
        const SizedBox(height: 24),
        Row(
          children: [
            Text(
              'Лимиты по категориям',
              style: TextStyle(
                color: AppColors.text,
                fontSize: 16,
                fontWeight: FontWeight.w700,
              ),
            ),
            const Spacer(),
            TextButton(
              onPressed: () {},
              style: TextButton.styleFrom(
                foregroundColor: AppColors.gold,
              ),
              child: const Text(
                '',
                style: TextStyle(fontSize: 12),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Align(
          alignment: Alignment.centerRight,
          child: OutlinedButton.icon(
            onPressed:
                canEditCategoryBudget ? () => onEditCategoryBudget(null) : null,
            icon: const Icon(Icons.add, size: 18),
            label: const Text('Добавить лимит'),
          ),
        ),
        const SizedBox(height: 12),
        if (plannedCategoryBudgets.isEmpty && categories.isEmpty)
          const EmptyState(
            message: 'Пока нет лимитов и расходов за этот месяц',
          )
        else ...[
          ...categories.map((category) {
            final planned = plannedCategoryBudgets[category] ?? 0;
            final spent = spentByCategory[category] ?? 0;
            final difference = planned - spent;

            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: InkWell(
                borderRadius: BorderRadius.circular(16),
                onTap:
                    planned > 0 ? () => onEditCategoryBudget(category) : null,
                child: StatCard(
                  category,
                  money(spent),
                  planned > 0
                      ? 'Общий лимит: ${money(planned)}\n${difference < 0 ? 'Превышение: ' : 'Остаток: '}'
                      : 'Лимит не установлен',
                  categoryIcon(category),
                  subtitleValue: planned > 0 ? money(difference.abs()) : null,
                  subtitleValueColor:
                      difference < 0 ? Colors.redAccent : Colors.green,
                ),
              ),
            );
          }),
        ],
        const SizedBox(height: 20),
        if (plannedCategoryTotal > monthlyBudget)
          Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.red.withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: Colors.red.withValues(alpha: 0.35),
              ),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.warning_amber_rounded,
                  color: Colors.red,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Лимиты по категориям превышают общий бюджет на ${money(plannedCategoryTotal - monthlyBudget)}',
                    style: const TextStyle(
                      color: Colors.red,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
        StatCard(
          'Нераспределённый бюджет',
          money(monthlyBudget - plannedCategoryTotal),
          plannedCategoryTotal > monthlyBudget
              ? 'Сумма лимитов превышает общий бюджет'
              : 'Не распределено по категориям',
          Icons.pie_chart_outline_rounded,
        ),
      ],
    );
  }
}
