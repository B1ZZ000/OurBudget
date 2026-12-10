import 'package:material_ui/material_ui.dart';

import '../models/financial_operation.dart';
import '../theme/app_colors.dart';
import '../utils/category_icons.dart';
import 'payer_option.dart';

class ExpenseDialog {
  static Future<Expense?> show({
    required BuildContext context,
    required Expense? editingExpense,
    required List<Map<String, dynamic>> householdProfiles,
    required String? currentUserId,
    required String Function(DateTime) dateLabel,
  }) async {
    final titleController = TextEditingController(
      text: editingExpense?.title ?? '',
    );
    final amountController = TextEditingController(
      text: editingExpense?.amount.toString() ?? '',
    );

    String? ownerId = editingExpense?.ownerId ?? currentUserId;

    final selectedProfiles = householdProfiles
        .where((profile) => profile['user_id'] == ownerId)
        .toList();

    String owner = selectedProfiles.isNotEmpty
        ? selectedProfiles.first['display_name'] as String
        : editingExpense?.owner ?? 'Участник';

    String category = editingExpense?.category ?? 'Другое';
    DateTime date = editingExpense?.date ?? DateTime.now();

    const categories = expenseCategories;

    try {
      return await showDialog<Expense>(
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
              editingExpense == null
                  ? 'Новый расход'
                  : 'Редактирование расхода',
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
            content: SizedBox(
              width: 420,
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: titleController,
                      autofocus: true,
                      decoration: const InputDecoration(
                        labelText: 'На что потратили',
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
                    const SizedBox(height: 13),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        'Категория',
                        style: TextStyle(
                          color: AppColors.muted,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    const SizedBox(height: 9),
                    InkWell(
                      borderRadius: BorderRadius.circular(16),
                      onTap: () async {
                        final pickedCategory =
                            await showModalBottomSheet<String>(
                          context: dialogContext,
                          backgroundColor: Colors.transparent,
                          isScrollControlled: true,
                          shape: const RoundedRectangleBorder(
                            borderRadius: BorderRadius.vertical(
                              top: Radius.circular(26),
                            ),
                          ),
                          clipBehavior: Clip.antiAlias,
                          builder: (sheetContext) => Container(
                            clipBehavior: Clip.antiAlias,
                            constraints: BoxConstraints(
                              maxHeight:
                                  MediaQuery.of(sheetContext).size.height * 0.7,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.surface2,
                              borderRadius: const BorderRadius.vertical(
                                top: Radius.circular(26),
                              ),
                              border: Border.all(color: AppColors.line),
                            ),
                            child: SafeArea(
                              top: false,
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const SizedBox(height: 12),
                                  Container(
                                    width: 38,
                                    height: 4,
                                    decoration: BoxDecoration(
                                      color: AppColors.muted
                                          .withValues(alpha: 0.4),
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                  ),
                                  Padding(
                                    padding: const EdgeInsets.fromLTRB(
                                      20,
                                      18,
                                      12,
                                      12,
                                    ),
                                    child: Row(
                                      children: [
                                        Expanded(
                                          child: Text(
                                            'Выберите категорию',
                                            style: TextStyle(
                                              color: AppColors.text,
                                              fontSize: 18,
                                              fontWeight: FontWeight.w700,
                                            ),
                                          ),
                                        ),
                                        IconButton(
                                          onPressed: () =>
                                              Navigator.pop(sheetContext),
                                          icon: Icon(
                                            Icons.close,
                                            color: AppColors.muted,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Flexible(
                                    child: ListView.separated(
                                      shrinkWrap: true,
                                      padding: const EdgeInsets.fromLTRB(
                                        14,
                                        0,
                                        14,
                                        16,
                                      ),
                                      itemCount: categories.length,
                                      separatorBuilder: (_, __) =>
                                          const SizedBox(height: 5),
                                      itemBuilder: (context, index) {
                                        final item = categories[index];
                                        final selected = category == item;

                                        return ListTile(
                                          shape: RoundedRectangleBorder(
                                            borderRadius:
                                                BorderRadius.circular(14),
                                          ),
                                          tileColor: selected
                                              ? AppColors.gold
                                                  .withValues(alpha: 0.12)
                                              : AppColors.surface,
                                          leading: Container(
                                            width: 40,
                                            height: 40,
                                            decoration: BoxDecoration(
                                              color: AppColors.gold
                                                  .withValues(alpha: 0.12),
                                              borderRadius:
                                                  BorderRadius.circular(12),
                                            ),
                                            child: Icon(
                                              categoryIcon(item),
                                              color: AppColors.gold,
                                              size: 20,
                                            ),
                                          ),
                                          title: Text(
                                            item,
                                            style: TextStyle(
                                              color: AppColors.text,
                                              fontWeight: selected
                                                  ? FontWeight.w600
                                                  : FontWeight.w400,
                                            ),
                                          ),
                                          trailing: selected
                                              ? Icon(
                                                  Icons.check_circle_rounded,
                                                  color: AppColors.gold,
                                                )
                                              : null,
                                          onTap: () =>
                                              Navigator.pop(sheetContext, item),
                                        );
                                      },
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );

                        if (pickedCategory != null) {
                          refreshDialog(() {
                            category = pickedCategory;
                          });
                        }
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 15,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: AppColors.line),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              categoryIcon(category),
                              color: AppColors.gold,
                              size: 21,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    category,
                                    style: TextStyle(
                                      color: AppColors.text,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  const SizedBox(height: 3),
                                  Text(
                                    'Выберите категорию расхода',
                                    style: TextStyle(
                                      color: AppColors.muted,
                                      fontSize: 11,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Icon(
                              Icons.keyboard_arrow_down_rounded,
                              color: AppColors.muted,
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        'Кто оплатил',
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
                    const SizedBox(height: 8),
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: Icon(
                        Icons.calendar_today_outlined,
                        color: AppColors.gold,
                      ),
                      title: const Text('Дата покупки'),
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
                    Expense(
                      id: editingExpense?.id,
                      title: titleController.text.trim(),
                      category: category,
                      amount: value,
                      owner: owner,
                      ownerId: ownerId,
                      date: date,
                      updatedAt: DateTime.now(),
                    ),
                  );
                },
                child: Text(
                  editingExpense == null ? 'Добавить' : 'Сохранить изменения',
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
