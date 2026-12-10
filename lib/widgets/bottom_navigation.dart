import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';

class BottomNavigation extends StatelessWidget {
  const BottomNavigation({
    super.key,
    required this.selectedIndex,
    required this.onItemSelected,
  });

  final int selectedIndex;
  final ValueChanged<int> onItemSelected;

  @override
  Widget build(BuildContext context) {
    final inactiveColor = Theme.of(context).colorScheme.onSurfaceVariant;

    final destinations = [
      (Icons.grid_view_outlined, Icons.grid_view, 'Главная'),
      (Icons.receipt_long_outlined, Icons.receipt_long, 'Операции'),
      (
        Icons.account_balance_wallet_outlined,
        Icons.account_balance_wallet,
        'План',
      ),
      (Icons.insert_chart_outlined, Icons.insert_chart, 'Статистика'),
      (Icons.description_outlined, Icons.description, 'Отчёты'),
      (Icons.settings_outlined, Icons.settings, 'Настройки'),
    ];

    final isIOS = Theme.of(context).platform == TargetPlatform.iOS;

    return Container(
      color: AppColors.surface,
      child: SafeArea(
        top: false,
        bottom: false,
        child: SizedBox(
          height: isIOS ? 72 : 66,
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: isIOS ? 10 : 0),
            child: Row(
              children: List.generate(destinations.length, (index) {
                final selected = selectedIndex == index;
                final destination = destinations[index];

                return Expanded(
                  child: InkWell(
                    onTap: () => onItemSelected(index),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          selected ? destination.$2 : destination.$1,
                          size: isIOS ? 27 : 22,
                          color: selected ? AppColors.gold : inactiveColor,
                        ),
                        const SizedBox(height: 4),
                        SizedBox(
                          width: double.infinity,
                          child: Text(
                            destination.$3,
                            maxLines: 1,
                            softWrap: false,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontFamily: 'Roboto',
                              fontSize: 9,
                              letterSpacing: -0.3,
                              fontWeight:
                                  selected ? FontWeight.w600 : FontWeight.w400,
                              color: selected ? AppColors.gold : inactiveColor,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }),
            ),
          ),
        ),
      ),
    );
  }
}
