import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';

class MonthSelector extends StatelessWidget {
  const MonthSelector({
    super.key,
    required this.monthLabel,
    required this.onPrevious,
    required this.onNext,
  });

  final String monthLabel;
  final VoidCallback onPrevious;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(
          'Ваши финансы',
          style: TextStyle(
            color: AppColors.text,
            fontSize: 23,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.7,
          ),
        ),
        const Spacer(),
        _monthButton(Icons.chevron_left_rounded, onPrevious),
        SizedBox(
          width: 104,
          child: Center(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                monthLabel,
                style: TextStyle(
                  color: AppColors.text,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ),
        _monthButton(Icons.chevron_right_rounded, onNext),
      ],
    );
  }

  Widget _monthButton(IconData icon, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        width: 34,
        height: 34,
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: AppColors.line),
        ),
        child: Icon(icon, size: 20, color: AppColors.muted),
      ),
    );
  }
}
