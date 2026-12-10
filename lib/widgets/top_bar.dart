import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';

class TopBar extends StatelessWidget {
  const TopBar({
    super.key,
    required this.desktop,
    required this.selectedIndex,
    required this.onThemePressed,
    required this.onInvitePressed,
    required this.onLogout,
  });

  final bool desktop;
  final int selectedIndex;
  final VoidCallback onThemePressed;
  final VoidCallback onInvitePressed;
  final Future<void> Function() onLogout;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 76,
      padding: EdgeInsets.symmetric(horizontal: desktop ? 34 : 20),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(color: AppColors.line, width: 0.7),
        ),
      ),
      child: Row(
        children: [
          if (!desktop) ...[
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                color: AppColors.gold.withValues(alpha: 0.13),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(
                Icons.account_balance_wallet_rounded,
                color: AppColors.gold,
                size: 18,
              ),
            ),
            const SizedBox(width: 10),
            const Text(
              'OurBudget',
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
            ),
          ] else ...[
            Text(
              [
                'Обзор бюджета',
                'История операций',
                'План',
                'Статистика',
                'Отчёты',
                'Настройки',
              ][selectedIndex],
              style: TextStyle(
                color: AppColors.text,
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
          const Spacer(),
          if (desktop) ...[
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 11,
                vertical: 8,
              ),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: AppColors.line),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.people_alt_outlined,
                    color: AppColors.gold,
                    size: 16,
                  ),
                  const SizedBox(width: 7),
                  Text(
                    'Общий бюджет',
                    style: TextStyle(color: AppColors.muted, fontSize: 11),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 6),
            IconButton(
              tooltip: 'Пригласить участника',
              onPressed: onInvitePressed,
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(
                minWidth: 38,
                minHeight: 38,
              ),
              icon: Icon(
                Icons.person_add_alt_1_rounded,
                color: AppColors.gold,
                size: 20,
              ),
            ),
          ],
          IconButton(
            tooltip: 'Оформление',
            onPressed: onThemePressed,
            icon: Icon(Icons.contrast_rounded, color: AppColors.gold),
          ),
          PopupMenuButton<String>(
            tooltip: 'Аккаунт',
            icon: Icon(
              Icons.account_circle_outlined,
              color: AppColors.gold,
            ),
            color: AppColors.surface2,
            surfaceTintColor: Colors.transparent,
            elevation: 10,
            shadowColor: Colors.black.withValues(alpha: 0.3),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
              side: BorderSide(color: AppColors.line),
            ),
            clipBehavior: Clip.antiAlias,
            menuPadding: EdgeInsets.zero,
            constraints: const BoxConstraints(minWidth: 220),
            onSelected: (value) async {
              if (value == 'logout') {
                await onLogout();
              }
            },
            itemBuilder: (context) => [
              PopupMenuItem<String>(
                value: 'logout',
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
                            padding: const EdgeInsets.symmetric(horizontal: 14),
                            decoration: BoxDecoration(
                              color: isHovered
                                  ? const Color(0xFFE07A7A)
                                      .withValues(alpha: 0.08)
                                  : Colors.transparent,
                              borderRadius: BorderRadius.zero,
                            ),
                            child: Row(
                              children: [
                                Container(
                                  width: 34,
                                  height: 34,
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFE07A7A)
                                        .withValues(alpha: 0.12),
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: const Icon(
                                    Icons.logout_rounded,
                                    color: Color(0xFFE07A7A),
                                    size: 18,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                const Text(
                                  'Выйти из аккаунта',
                                  style: TextStyle(
                                    color: Color(0xFFE07A7A),
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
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
        ],
      ),
    );
  }
}
