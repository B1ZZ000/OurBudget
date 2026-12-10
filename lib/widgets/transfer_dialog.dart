import 'package:material_ui/material_ui.dart';

import '../models/financial_operation.dart';
import '../theme/app_colors.dart';
import 'payer_option.dart';

class TransferDialog {
  static Future<Transfer?> show({
    required BuildContext context,
    required Transfer? editingTransfer,
    required List<Map<String, dynamic>> householdProfiles,
    required String? currentUserId,
    required String Function(DateTime) dateLabel,
  }) async {
    final titleController = TextEditingController(
      text: editingTransfer?.title ?? '',
    );
    final amountController = TextEditingController(
      text: editingTransfer?.amount.toString() ?? '',
    );

    String? fromOwnerId = editingTransfer?.fromOwnerId ??
        (editingTransfer == null ? currentUserId : null);
    String? toOwnerId = editingTransfer?.toOwnerId;

    final fromProfiles = householdProfiles
        .where((profile) => profile['user_id'] == fromOwnerId)
        .toList();
    final toProfiles = householdProfiles
        .where((profile) => profile['user_id'] == toOwnerId)
        .toList();

    String fromOwner = fromProfiles.isNotEmpty
        ? fromProfiles.first['display_name'] as String
        : editingTransfer?.fromOwner ?? 'Участник';

    String toOwner = toProfiles.isNotEmpty
        ? toProfiles.first['display_name'] as String
        : editingTransfer?.toOwner ?? 'Участник';

    DateTime date = editingTransfer?.date ?? DateTime.now();

    try {
      return await showDialog<Transfer>(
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
              editingTransfer == null
                  ? 'Новый перевод'
                  : 'Редактирование перевода',
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
            content: SizedBox(
              width: 420,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: amountController,
                    autofocus: true,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: const InputDecoration(
                      labelText: 'Сумма перевода',
                      suffixText: '₽',
                      prefixIcon: Icon(Icons.payments_outlined),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      'Отправитель',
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
                            selected: fromOwnerId == profileId,
                            onTap: () => refreshDialog(() {
                              fromOwnerId = profileId;
                              fromOwner = profileName;
                            }),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 16),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      'Получатель',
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
                            selected: toOwnerId == profileId,
                            onTap: () => refreshDialog(() {
                              toOwnerId = profileId;
                              toOwner = profileName;
                            }),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: titleController,
                    decoration: const InputDecoration(
                      labelText: 'Комментарий (необязательно)',
                      prefixIcon: Icon(Icons.edit_outlined),
                    ),
                  ),
                  const SizedBox(height: 8),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: Icon(
                      Icons.calendar_today_outlined,
                      color: AppColors.gold,
                    ),
                    title: const Text('Дата перевода'),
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

                  if (value == null ||
                      value <= 0 ||
                      fromOwnerId == null ||
                      toOwnerId == null ||
                      fromOwnerId == toOwnerId) {
                    return;
                  }

                  Navigator.pop(
                    dialogContext,
                    Transfer(
                      id: editingTransfer?.id,
                      title: titleController.text.trim(),
                      amount: value,
                      fromOwner: fromOwner,
                      fromOwnerId: fromOwnerId,
                      toOwner: toOwner,
                      toOwnerId: toOwnerId,
                      date: date,
                      updatedAt: DateTime.now(),
                    ),
                  );
                },
                child: Text(
                  editingTransfer == null ? 'Добавить' : 'Сохранить изменения',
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
