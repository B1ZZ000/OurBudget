import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';

class MonthlyBudgetDialog {
  static Future<double?> show({
    required BuildContext context,
    required double currentAmount,
  }) async {
    final controller = TextEditingController(
      text: currentAmount > 0 ? currentAmount.toStringAsFixed(2) : '',
    );

    try {
      return await showDialog<double>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          scrollable: true,
          backgroundColor: AppColors.surface2,
          surfaceTintColor: Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(22),
            side: BorderSide(color: AppColors.line),
          ),
          title: const Text(
            'Бюджет на месяц',
            style: TextStyle(fontWeight: FontWeight.w700),
          ),
          content: SizedBox(
            width: 360,
            child: TextField(
              controller: controller,
              autofocus: true,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: const InputDecoration(
                labelText: 'Сумма бюджета',
                suffixText: '₽',
                prefixIcon: Icon(Icons.account_balance_wallet_outlined),
              ),
            ),
          ),
          actionsAlignment: MainAxisAlignment.spaceBetween,
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Отмена'),
            ),
            FilledButton(
              onPressed: () {
                final normalized = controller.text
                    .trim()
                    .replaceAll(' ', '')
                    .replaceAll(',', '.');
                final amount = double.tryParse(normalized);

                if (amount == null || !amount.isFinite || amount < 0) {
                  ScaffoldMessenger.of(dialogContext).showSnackBar(
                    const SnackBar(
                      content: Text('Введите корректную сумму'),
                    ),
                  );
                  return;
                }

                Navigator.pop(dialogContext, amount);
              },
              child: const Text('Сохранить'),
            ),
          ],
        ),
      );
    } finally {
      controller.dispose();
    }
  }
}
