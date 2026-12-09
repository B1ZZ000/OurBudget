import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';

class StatCard extends StatelessWidget {
  const StatCard(
    this.title,
    this.value,
    this.subtitle,
    this.icon, {
    super.key,
    this.subtitleColor,
    this.subtitleValue,
    this.subtitleValueColor,
  });

  final String title;
  final String value;
  final String subtitle;
  final IconData icon;
  final Color? subtitleColor;
  final String? subtitleValue;
  final Color? subtitleValueColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.line),
      ),
      child: Row(
        children: [
          Container(
            width: 43,
            height: 43,
            decoration: BoxDecoration(
              color: AppColors.gold.withValues(alpha: 0.11),
              borderRadius: BorderRadius.circular(13),
            ),
            child: Icon(icon, color: AppColors.gold),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(color: AppColors.muted, fontSize: 11),
                ),
                const SizedBox(height: 5),
                Text(
                  value,
                  style: TextStyle(
                    color: AppColors.text,
                    fontSize: 23,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 3),
                subtitleValue == null
                    ? Text(
                        subtitle,
                        style: TextStyle(
                          color: subtitleColor ?? AppColors.muted,
                          fontSize: 12,
                        ),
                      )
                    : Text.rich(
                        TextSpan(
                          children: [
                            TextSpan(text: subtitle),
                            TextSpan(
                              text: subtitleValue,
                              style: TextStyle(
                                color: subtitleValueColor ?? AppColors.muted,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                        style: TextStyle(
                          color: subtitleColor ?? AppColors.muted,
                          fontSize: 12,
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
