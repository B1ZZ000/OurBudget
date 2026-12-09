import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import '../utils/category_icons.dart';
import 'empty_state.dart';
import 'month_selector.dart';
import 'stat_card.dart';

class ReportsPage extends StatelessWidget {
  const ReportsPage({
    super.key,
    required this.monthLabel,
    required this.onPreviousMonth,
    required this.onNextMonth,
    required this.profiles,
    required this.selectedOwner,
    required this.onOwnerChanged,
    required this.total,
    required this.categoryTotals,
    required this.plannedCategoryBudgets,
    required this.categories,
    required this.money,
  });

  final String monthLabel;
  final VoidCallback onPreviousMonth;
  final VoidCallback onNextMonth;
  final List<Map<String, dynamic>> profiles;
  final String selectedOwner;
  final ValueChanged<String> onOwnerChanged;
  final double total;
  final Map<String, double> categoryTotals;
  final Map<String, double> plannedCategoryBudgets;
  final List<String> categories;
  final String Function(num) money;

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
        const SizedBox(height: 16),
        Text(
          'Отчёт для',
          style: TextStyle(
            color: AppColors.text,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            ChoiceChip(
              label: const Text('Вся семья'),
              selected: selectedOwner == 'Все',
              onSelected: (_) => onOwnerChanged('Все'),
            ),
            ...profiles.map((profile) {
              final participantId = profile['user_id'] as String;
              final participantName = profile['display_name'] as String;

              return ChoiceChip(
                label: Text(participantName),
                selected: selectedOwner == participantId,
                onSelected: (_) => onOwnerChanged(participantId),
              );
            }),
          ],
        ),
        const SizedBox(height: 22),
        StatCard(
          'Итог за месяц',
          money(total),
          selectedOwner == 'Все'
              ? 'Расходы всей семьи'
              : 'Расходы выбранного участника',
          Icons.description_outlined,
        ),
        const SizedBox(height: 24),
        Text(
          'Расходы по категориям',
          style: TextStyle(
            color: AppColors.text,
            fontSize: 16,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 12),
        if (categoryTotals.isEmpty)
          const EmptyState(
            message: 'Нет расходов за выбранный месяц',
          )
        else
          ...categories
              .where((category) => categoryTotals.containsKey(category))
              .map((category) {
            final spent = categoryTotals[category]!;
            final planned = plannedCategoryBudgets[category] ?? 0;
            final difference = planned - spent;

            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: StatCard(
                category,
                money(spent),
                planned > 0
                    ? 'Общий лимит: ${money(planned)}\n'
                        '${difference < 0 ? 'Превышение: ' : 'Остаток: '}'
                    : 'Лимит не установлен',
                categoryIcon(category),
                subtitleValue: planned > 0 ? money(difference.abs()) : null,
                subtitleValueColor:
                    difference < 0 ? Colors.redAccent : Colors.green,
              ),
            );
          }),
        const SizedBox(height: 18),
      ],
    );
  }
}
