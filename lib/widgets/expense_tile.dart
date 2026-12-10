import 'package:material_ui/material_ui.dart';

import '../models/financial_operation.dart';
import '../theme/app_colors.dart';

class ExpenseTile extends StatelessWidget {
  const ExpenseTile({
    super.key,
    required this.expense,
    required this.isHighlighted,
    this.isGrouped = false,
    required this.highlightedKey,
    required this.participant,
    required this.date,
    required this.amount,
    required this.icon,
    required this.onEdit,
    required this.onDelete,
  });

  final Expense expense;
  final bool isHighlighted;
  final bool isGrouped;
  final Key? highlightedKey;
  final String participant;
  final String date;
  final String amount;
  final IconData icon;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeOutCubic,
      key: isHighlighted ? highlightedKey : null,
      margin: EdgeInsets.only(bottom: isGrouped ? 0 : 8),
      padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 12),
      decoration: BoxDecoration(
        color: isHighlighted
            ? AppColors.gold.withValues(alpha: 0.10)
            : isGrouped
                ? Colors.transparent
                : AppColors.surface,
        borderRadius: BorderRadius.circular(isGrouped ? 0 : 15),
        border: isHighlighted
            ? Border.all(color: AppColors.gold, width: 1.8)
            : isGrouped
                ? null
                : Border.all(
                    color: AppColors.line.withValues(alpha: 0.75),
                  ),
      ),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: AppColors.gold.withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(13),
            ),
            child: Icon(icon, color: AppColors.gold, size: 19),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  expense.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: AppColors.text,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${expense.category}  ·  $participant  ·  $date',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: AppColors.muted,
                    fontSize: 10,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Text(
            '−$amount',
            style: TextStyle(
              color: AppColors.text,
              fontSize: 13,
              fontWeight: FontWeight.w700,
            ),
          ),
          Theme(
            data: Theme.of(context).copyWith(
              hoverColor: Colors.transparent,
              focusColor: AppColors.gold.withValues(alpha: 0.10),
              splashColor: AppColors.gold.withValues(alpha: 0.08),
              highlightColor: AppColors.gold.withValues(alpha: 0.05),
            ),
            child: PopupMenuButton<String>(
              color: AppColors.surface2,
              elevation: 10,
              menuPadding: EdgeInsets.zero,
              constraints: const BoxConstraints(minWidth: 180),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
                side: BorderSide(
                  color: AppColors.line,
                  width: 1,
                ),
              ),
              icon: Icon(
                Icons.more_vert,
                color: AppColors.muted,
                size: 19,
              ),
              onSelected: (value) {
                if (value == 'edit') onEdit();
                if (value == 'delete') onDelete();
              },
              itemBuilder: (context) => [
                PopupMenuItem(
                  value: 'edit',
                  height: 44,
                  padding: EdgeInsets.zero,
                  child: Builder(
                    builder: (context) {
                      var isHovered = false;

                      return StatefulBuilder(
                        builder: (context, setItemState) {
                          return MouseRegion(
                            cursor: SystemMouseCursors.basic,
                            onEnter: (_) {
                              setItemState(() => isHovered = true);
                            },
                            onExit: (_) {
                              setItemState(() => isHovered = false);
                            },
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 120),
                              height: 44,
                              width: double.infinity,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                              ),
                              decoration: BoxDecoration(
                                color: isHovered
                                    ? AppColors.gold.withValues(alpha: 0.08)
                                    : Colors.transparent,
                                borderRadius: const BorderRadius.vertical(
                                  top: Radius.circular(14),
                                ),
                              ),
                              child: Row(
                                children: [
                                  Icon(
                                    Icons.edit_outlined,
                                    color: AppColors.gold,
                                    size: 18,
                                  ),
                                  const SizedBox(width: 12),
                                  Text(
                                    'Редактировать',
                                    style: TextStyle(
                                      color: AppColors.text,
                                      fontSize: 13,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      );
                    },
                  ),
                ),
                const PopupMenuDivider(height: 1),
                PopupMenuItem(
                  value: 'delete',
                  height: 44,
                  padding: EdgeInsets.zero,
                  child: Builder(
                    builder: (context) {
                      var isHovered = false;

                      return StatefulBuilder(
                        builder: (context, setItemState) {
                          return MouseRegion(
                            cursor: SystemMouseCursors.basic,
                            onEnter: (_) {
                              setItemState(() => isHovered = true);
                            },
                            onExit: (_) {
                              setItemState(() => isHovered = false);
                            },
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 120),
                              height: 44,
                              width: double.infinity,
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 14),
                              decoration: BoxDecoration(
                                color: isHovered
                                    ? AppColors.red.withValues(alpha: 0.08)
                                    : Colors.transparent,
                                borderRadius: const BorderRadius.vertical(
                                  bottom: Radius.circular(14),
                                ),
                              ),
                              child: Row(
                                children: [
                                  Icon(
                                    Icons.delete_outline,
                                    color: AppColors.red,
                                    size: 18,
                                  ),
                                  const SizedBox(width: 12),
                                  Text(
                                    'Удалить',
                                    style: TextStyle(
                                      color: AppColors.red,
                                      fontSize: 13,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
