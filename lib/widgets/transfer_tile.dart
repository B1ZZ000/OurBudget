import 'package:material_ui/material_ui.dart';

import '../models/financial_operation.dart';
import '../theme/app_colors.dart';

class TransferTile extends StatelessWidget {
  const TransferTile({
    super.key,
    required this.transfer,
    required this.isHighlighted,
    this.isGrouped = false,
    required this.highlightedKey,
    required this.fromParticipant,
    required this.toParticipant,
    required this.date,
    required this.amount,
    required this.onEdit,
    required this.onDelete,
  });

  final Transfer transfer;
  final bool isHighlighted;
  final bool isGrouped;
  final Key? highlightedKey;
  final String fromParticipant;
  final String toParticipant;
  final String date;
  final String amount;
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
            child: Icon(
              Icons.swap_horiz_rounded,
              color: AppColors.gold,
              size: 21,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '$fromParticipant → $toParticipant',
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
                  transfer.title.isEmpty
                      ? 'Перевод  ·  $date'
                      : '${transfer.title}  ·  $date',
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
            amount,
            style: TextStyle(
              color: AppColors.gold,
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
                side: BorderSide(color: AppColors.line),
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
                  child: _TransferMenuItem(
                    label: 'Редактировать',
                    icon: Icons.edit_outlined,
                    color: AppColors.gold,
                    hoverColor: AppColors.gold.withValues(alpha: 0.08),
                    top: true,
                  ),
                ),
                const PopupMenuDivider(height: 1),
                PopupMenuItem(
                  value: 'delete',
                  height: 44,
                  padding: EdgeInsets.zero,
                  child: _TransferMenuItem(
                    label: 'Удалить',
                    icon: Icons.delete_outline,
                    color: AppColors.red,
                    hoverColor: AppColors.red.withValues(alpha: 0.08),
                    bottom: true,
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

class _TransferMenuItem extends StatefulWidget {
  const _TransferMenuItem({
    required this.label,
    required this.icon,
    required this.color,
    required this.hoverColor,
    this.top = false,
    this.bottom = false,
  });

  final String label;
  final IconData icon;
  final Color color;
  final Color hoverColor;
  final bool top;
  final bool bottom;

  @override
  State<_TransferMenuItem> createState() => _TransferMenuItemState();
}

class _TransferMenuItemState extends State<_TransferMenuItem> {
  bool isHovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.basic,
      onEnter: (_) => setState(() => isHovered = true),
      onExit: (_) => setState(() => isHovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 120),
        height: 44,
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 14),
        decoration: BoxDecoration(
          color: isHovered ? widget.hoverColor : Colors.transparent,
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(widget.top ? 14 : 0),
            bottom: Radius.circular(widget.bottom ? 14 : 0),
          ),
        ),
        child: Row(
          children: [
            Icon(widget.icon, color: widget.color, size: 18),
            const SizedBox(width: 12),
            Text(
              widget.label,
              style: TextStyle(
                color: widget.color == AppColors.red
                    ? AppColors.red
                    : AppColors.text,
                fontSize: 13,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
