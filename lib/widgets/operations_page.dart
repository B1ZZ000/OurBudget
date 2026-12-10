import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import 'empty_state.dart';
import 'month_selector.dart';

class OperationsPage extends StatelessWidget {
  final String monthLabel;
  final VoidCallback onPreviousMonth;
  final VoidCallback onNextMonth;
  final String operationFilter;
  final ValueChanged<String> onFilterChanged;
  final List<Widget> operations;
  final int operationCount;

  const OperationsPage({
    super.key,
    required this.monthLabel,
    required this.onPreviousMonth,
    required this.onNextMonth,
    required this.operationFilter,
    required this.onFilterChanged,
    required this.operations,
    required this.operationCount,
  });

  String get _emptyMessage {
    if (operationFilter == 'Доходы') {
      return 'За этот месяц доходов пока нет';
    }

    if (operationFilter == 'Расходы') {
      return 'За этот месяц расходов пока нет';
    }

    return 'За этот месяц операций пока нет';
  }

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
        Container(
          height: 44,
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: AppColors.surface2,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.line),
          ),
          child: Row(
            children: [
              _filterButton('Все'),
              _filterButton('Расходы'),
              _filterButton('Доходы'),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Text(
          '$operationCount операций за выбранный месяц',
          style: TextStyle(
            color: AppColors.muted,
            fontSize: 12,
          ),
        ),
        const SizedBox(height: 18),
        if (operations.isEmpty)
          EmptyState(message: _emptyMessage)
        else
          ...operations,
      ],
    );
  }

  Widget _filterButton(String label) {
    final selected = operationFilter == label;

    return Expanded(
      child: GestureDetector(
        onTap: () => onFilterChanged(label),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: selected
                ? AppColors.gold.withValues(alpha: 0.16)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Text(
            label,
            maxLines: 1,
            softWrap: false,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: selected ? AppColors.gold : AppColors.text,
              fontSize: 13,
              fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }
}
