import 'package:material_ui/material_ui.dart';

import '../models/financial_operation.dart';
import '../theme/app_colors.dart';
import 'payer_option.dart';

class IncomeDialog {
  static Future<Income?> show({
    required BuildContext context,
    required Income? editingIncome,
    required List<Map<String, dynamic>> householdProfiles,
    required String? currentUserId,
    required String Function(DateTime) dateLabel,
  }) async {
    final titleController = TextEditingController(
      text: editingIncome?.title ?? '',
    );
    final amountController = TextEditingController(
      text: editingIncome?.amount.toString() ?? '',
    );

    String? ownerId = editingIncome?.ownerId ??
        (editingIncome == null ? currentUserId : null);

    final selectedProfiles = householdProfiles
        .where((profile) => profile['user_id'] == ownerId)
        .toList();

    String owner = selectedProfiles.isNotEmpty
        ? selectedProfiles.first['display_name'] as String
        : editingIncome?.owner ?? 'Участник';

    DateTime date = editingIncome?.date ?? DateTime.now();

    try {
      return await showDialog<Income>(
        context: context,
        builder: (dialogContext) => StatefulBuilder(
          builder: (context, refreshDialog) => AlertDialog(
            scrollable: true,
            backgroundColor: AppColors.surface2,
            surfaceTintColor: Colors.transparent,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(22),
              side: BorderSide(color: AppColors.line),
            ),
            title: Text(
              editingIncome == null ? 'Новый доход' : 'Редактирование дохода',
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
            content: SizedBox(
              width: 420,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: titleController,
                    autofocus: true,
                    decoration: const InputDecoration(
                      labelText: 'Источник дохода',
                      prefixIcon: Icon(Icons.edit_outlined),
                    ),
                  ),
                  const SizedBox(height: 13),
                  TextField(
                    controller: amountController,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: const InputDecoration(
                      labelText: 'Сумма',
                      suffixText: '₽',
                      prefixIcon: Icon(Icons.payments_outlined),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      'Кому поступили деньги',
                      style: TextStyle(
                        color: AppColors.muted,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: householdProfiles.map((profile) {
                      final profileId = profile['user_id'] as String;
                      final profileName = profile['display_name'] as String;

                      return Expanded(
                        child: Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: PayerOption(
                            label: profileName,
                            icon: Icons.person_outline_rounded,
                            selected: ownerId == profileId,
                            onTap: () => refreshDialog(() {
                              ownerId = profileId;
                              owner = profileName;
                            }),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 8),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: Icon(
                      Icons.calendar_today_outlined,
                      color: AppColors.gold,
                    ),
                    title: const Text('Дата получения'),
                    subtitle: Text(dateLabel(date)),
                    trailing: Icon(
                      Icons.chevron_right,
                      color: AppColors.muted,
                    ),
                    onTap: () async {
                      final picked = await showDatePicker(
                        context: context,
                        initialDate: date,
                        firstDate: DateTime(2020),
                        lastDate: DateTime(2035),
                      );

                      if (picked != null) {
                        refreshDialog(() => date = picked);
                      }
                    },
                  ),
                ],
              ),
            ),
            actionsAlignment: MainAxisAlignment.spaceBetween,
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext),
                child: const Text('Отмена'),
              ),
              FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.gold,
                  foregroundColor: AppColors.bg,
                ),
                onPressed: () {
                  final value = double.tryParse(
                    amountController.text
                        .trim()
                        .replaceAll(' ', '')
                        .replaceAll(',', '.'),
                  );

                  if (titleController.text.trim().isEmpty ||
                      value == null ||
                      value <= 0) {
                    return;
                  }

                  Navigator.pop(
                    dialogContext,
                    Income(
                      id: editingIncome?.id,
                      title: titleController.text.trim(),
                      amount: value,
                      owner: owner,
                      ownerId: ownerId,
                      date: date,
                      updatedAt: DateTime.now(),
                    ),
                  );
                },
                child: Text(
                  editingIncome == null ? 'Добавить' : 'Сохранить изменения',
                ),
              ),
            ],
          ),
        ),
      );
    } finally {
      titleController.dispose();
      amountController.dispose();
    }
  }
}
