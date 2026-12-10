import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';

class ProfileDialog {
  static Future<Map<String, String>?> show({
    required BuildContext context,
    required String initialName,
    required String initialGender,
  }) async {
    final nameController = TextEditingController(text: initialName);
    String selectedGender = initialGender;

    try {
      return await showDialog<Map<String, String>>(
        context: context,
        builder: (dialogContext) => StatefulBuilder(
          builder: (context, refreshDialog) => AlertDialog(
            scrollable: true,
            title: const Text('Мой профиль'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameController,
                  maxLength: 30,
                  decoration: const InputDecoration(
                    labelText: 'Ваше имя',
                    hintText: 'Введите имя',
                  ),
                ),
                const SizedBox(height: 12),
                InkWell(
                  borderRadius: BorderRadius.circular(16),
                  onTap: () async {
                    final gender = await showModalBottomSheet<String>(
                      context: dialogContext,
                      backgroundColor: Colors.transparent,
                      isScrollControlled: true,
                      builder: (sheetContext) => Container(
                        clipBehavior: Clip.antiAlias,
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
                                  color: AppColors.muted.withValues(alpha: 0.4),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                              ),
                              Padding(
                                padding:
                                    const EdgeInsets.fromLTRB(20, 18, 12, 12),
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        'Выберите пол',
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
                              ...[
                                ('Мужской', Icons.male_rounded),
                                ('Женский', Icons.female_rounded),
                                ('Не указан', Icons.person_outline_rounded),
                              ].map((item) {
                                final selected = selectedGender == item.$1;

                                return Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 14,
                                    vertical: 3,
                                  ),
                                  child: ListTile(
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(14),
                                    ),
                                    tileColor: selected
                                        ? AppColors.gold.withValues(alpha: 0.12)
                                        : AppColors.surface,
                                    leading: Container(
                                      width: 40,
                                      height: 40,
                                      decoration: BoxDecoration(
                                        color: AppColors.gold.withValues(
                                          alpha: 0.12,
                                        ),
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: Icon(
                                        item.$2,
                                        color: AppColors.gold,
                                        size: 20,
                                      ),
                                    ),
                                    title: Text(
                                      item.$1,
                                      style: TextStyle(
                                        color: AppColors.text,
                                        fontWeight: selected
                                            ? FontWeight.w700
                                            : FontWeight.w500,
                                      ),
                                    ),
                                    trailing: selected
                                        ? Icon(
                                            Icons.check_rounded,
                                            color: AppColors.gold,
                                          )
                                        : null,
                                    onTap: () =>
                                        Navigator.pop(sheetContext, item.$1),
                                  ),
                                );
                              }),
                              const SizedBox(height: 12),
                            ],
                          ),
                        ),
                      ),
                    );

                    if (gender != null) {
                      refreshDialog(() {
                        selectedGender = gender;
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
                            Icons.person_outline_rounded,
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
                                'Пол',
                                style: TextStyle(
                                  color: AppColors.muted,
                                  fontSize: 11,
                                ),
                              ),
                              const SizedBox(height: 3),
                              Text(
                                selectedGender,
                                style: TextStyle(
                                  color: AppColors.text,
                                  fontWeight: FontWeight.w600,
                                  fontSize: 14,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Icon(
                          Icons.keyboard_arrow_down_rounded,
                          color: AppColors.muted,
                          size: 23,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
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
                  final name = nameController.text.trim();

                  if (name.isEmpty) {
                    ScaffoldMessenger.of(dialogContext).showSnackBar(
                      const SnackBar(
                        content: Text('Введите ваше имя'),
                      ),
                    );
                    return;
                  }

                  Navigator.pop(dialogContext, {
                    'display_name': name,
                    'gender': selectedGender,
                  });
                },
                child: const Text('Сохранить'),
              ),
            ],
          ),
        ),
      );
    } finally {
      nameController.dispose();
    }
  }
}
