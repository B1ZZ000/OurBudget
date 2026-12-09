import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import '../utils/category_icons.dart';

class CategoryBudgetDialog {
  static Future<Map<String, dynamic>?> show({
    required BuildContext context,
    required String? editingCategory,
    required double currentAmount,
  }) async {
    final controller = TextEditingController(
      text: editingCategory != null ? currentAmount.toStringAsFixed(2) : '',
    );

    String selectedCategory = editingCategory ?? expenseCategories.first;

    try {
      return await showDialog<Map<String, dynamic>>(
        context: context,
        builder: (dialogContext) => StatefulBuilder(
          builder: (context, refreshDialog) => Dialog(
            backgroundColor: AppColors.surface2,
            surfaceTintColor: Colors.transparent,
            insetPadding: const EdgeInsets.symmetric(
              horizontal: 20,
              vertical: 24,
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(26),
              side: BorderSide(color: AppColors.line),
            ),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(22),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 46,
                          height: 46,
                          decoration: BoxDecoration(
                            color: AppColors.gold.withValues(alpha: 0.13),
                            borderRadius: BorderRadius.circular(15),
                          ),
                          child: Icon(
                            Icons.account_balance_wallet_outlined,
                            color: AppColors.gold,
                            size: 23,
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                editingCategory == null
                                    ? 'Новый лимит'
                                    : 'Лимит категории',
                                style: const TextStyle(
                                  fontSize: 19,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 3),
                              Text(
                                'Планирование расходов',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: AppColors.muted,
                                ),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          onPressed: () => Navigator.pop(dialogContext),
                          icon: Icon(
                            Icons.close,
                            color: AppColors.muted,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 26),
                    Text(
                      'КАТЕГОРИЯ',
                      style: TextStyle(
                        color: AppColors.muted,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1,
                      ),
                    ),
                    const SizedBox(height: 9),
                    InkWell(
                      borderRadius: BorderRadius.circular(16),
                      onTap: editingCategory != null
                          ? null
                          : () async {
                              final category =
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
                                    maxHeight: MediaQuery.of(sheetContext)
                                            .size
                                            .height *
                                        0.7,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppColors.surface2,
                                    borderRadius: const BorderRadius.vertical(
                                      top: Radius.circular(26),
                                    ),
                                    border: Border.all(
                                      color: AppColors.line,
                                    ),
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
                                            color: AppColors.muted.withValues(
                                              alpha: 0.4,
                                            ),
                                            borderRadius:
                                                BorderRadius.circular(10),
                                          ),
                                        ),
                                        Padding(
                                          padding: const EdgeInsets.fromLTRB(
                                            20,
                                            20,
                                            20,
                                            12,
                                          ),
                                          child: Row(
                                            children: [
                                              const Expanded(
                                                child: Text(
                                                  'Выберите категорию',
                                                  style: TextStyle(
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
                                            itemCount: expenseCategories.length,
                                            separatorBuilder: (_, __) =>
                                                const SizedBox(height: 4),
                                            itemBuilder: (context, index) {
                                              final category =
                                                  expenseCategories[index];
                                              final selected =
                                                  category == selectedCategory;

                                              return ListTile(
                                                shape: RoundedRectangleBorder(
                                                  borderRadius:
                                                      BorderRadius.circular(14),
                                                ),
                                                tileColor: selected
                                                    ? AppColors.gold.withValues(
                                                        alpha: 0.12,
                                                      )
                                                    : AppColors.surface,
                                                leading: Container(
                                                  width: 40,
                                                  height: 40,
                                                  decoration: BoxDecoration(
                                                    color: AppColors.gold
                                                        .withValues(
                                                            alpha: 0.12),
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                      12,
                                                    ),
                                                  ),
                                                  child: Icon(
                                                    categoryIcon(category),
                                                    color: AppColors.gold,
                                                    size: 20,
                                                  ),
                                                ),
                                                title: Text(
                                                  category,
                                                  style: TextStyle(
                                                    fontWeight: selected
                                                        ? FontWeight.w700
                                                        : FontWeight.w500,
                                                  ),
                                                ),
                                                trailing: selected
                                                    ? Icon(
                                                        Icons.check_circle,
                                                        color: AppColors.gold,
                                                      )
                                                    : null,
                                                onTap: () => Navigator.pop(
                                                  sheetContext,
                                                  category,
                                                ),
                                              );
                                            },
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              );

                              if (category != null) {
                                refreshDialog(() {
                                  selectedCategory = category;
                                });
                              }
                            },
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 15,
                          vertical: 15,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: AppColors.line),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 42,
                              height: 42,
                              decoration: BoxDecoration(
                                color: AppColors.gold.withValues(alpha: 0.12),
                                borderRadius: BorderRadius.circular(13),
                              ),
                              child: Icon(
                                categoryIcon(selectedCategory),
                                color: AppColors.gold,
                                size: 21,
                              ),
                            ),
                            const SizedBox(width: 13),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    selectedCategory,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w600,
                                      fontSize: 14,
                                    ),
                                  ),
                                  const SizedBox(height: 3),
                                  Text(
                                    editingCategory != null
                                        ? 'Категорию нельзя изменить'
                                        : 'Нажмите, чтобы выбрать',
                                    style: TextStyle(
                                      color: AppColors.muted,
                                      fontSize: 11,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Icon(
                              editingCategory != null
                                  ? Icons.lock_outline
                                  : Icons.keyboard_arrow_down_rounded,
                              color: AppColors.muted,
                              size: 23,
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 22),
                    Text(
                      'МЕСЯЧНЫЙ ЛИМИТ',
                      style: TextStyle(
                        color: AppColors.muted,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1,
                      ),
                    ),
                    const SizedBox(height: 9),
                    TextField(
                      controller: controller,
                      autofocus: true,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w600,
                      ),
                      decoration: InputDecoration(
                        hintText: '0',
                        suffixText: '₽',
                        prefixIcon: const Icon(Icons.payments_outlined),
                        filled: true,
                        fillColor: AppColors.surface,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: BorderSide(color: AppColors.line),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: BorderSide(color: AppColors.line),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: BorderSide(
                            color: AppColors.gold,
                            width: 1.5,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 26),
                    Row(
                      children: [
                        if (editingCategory != null)
                          IconButton(
                            tooltip: 'Удалить лимит',
                            onPressed: () {
                              Navigator.pop(dialogContext, {
                                'category': selectedCategory,
                                'delete': true,
                              });
                            },
                            icon: const Icon(
                              Icons.delete_outline,
                              color: Colors.red,
                            ),
                          ),
                        const Spacer(),
                        TextButton(
                          onPressed: () => Navigator.pop(dialogContext),
                          child: const Text('Отмена'),
                        ),
                        const SizedBox(width: 8),
                        FilledButton(
                          style: FilledButton.styleFrom(
                            backgroundColor: AppColors.gold,
                            foregroundColor: Colors.black,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 20,
                              vertical: 13,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(13),
                            ),
                          ),
                          onPressed: () {
                            final normalized = controller.text
                                .trim()
                                .replaceAll(' ', '')
                                .replaceAll(',', '.');
                            final amount = double.tryParse(normalized);

                            if (amount == null ||
                                !amount.isFinite ||
                                amount <= 0) {
                              ScaffoldMessenger.of(dialogContext).showSnackBar(
                                const SnackBar(
                                  content: Text('Введите сумму больше нуля'),
                                ),
                              );
                              return;
                            }

                            Navigator.pop(dialogContext, {
                              'category': selectedCategory,
                              'amount': amount,
                            });
                          },
                          child: const Text('Сохранить'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
    } finally {
      controller.dispose();
    }
  }
}
