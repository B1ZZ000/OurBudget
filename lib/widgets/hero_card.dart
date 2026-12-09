import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';

class HeroCard extends StatelessWidget {
  const HeroCard({
    super.key,
    required this.total,
    required this.firstName,
    required this.firstAmount,
    required this.secondName,
    required this.secondAmount,
    required this.money,
  });

  final double total;
  final String firstName;
  final double firstAmount;
  final String secondName;
  final double secondAmount;
  final String Function(double) money;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppColors.heroStart,
            AppColors.surface2,
            AppColors.surface,
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: AppColors.gold.withValues(alpha: 0.25),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.18),
            blurRadius: 25,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 31,
                height: 31,
                decoration: BoxDecoration(
                  color: AppColors.gold.withValues(alpha: 0.13),
                  borderRadius: BorderRadius.circular(9),
                ),
                child: Icon(
                  Icons.account_balance_wallet_outlined,
                  color: AppColors.gold,
                  size: 17,
                ),
              ),
              const SizedBox(width: 10),
              Text(
                'ОБЩИЕ РАСХОДЫ ЗА МЕСЯЦ',
                style: TextStyle(
                  color: AppColors.muted,
                  fontSize: 10,
                  letterSpacing: 1.25,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 15),
          Text(
            money(total),
            style: TextStyle(
              color: AppColors.text,
              fontSize: 36,
              fontWeight: FontWeight.w800,
              letterSpacing: -1.1,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Все расходы вашей общей книги',
            style: TextStyle(color: AppColors.muted, fontSize: 12),
          ),
          const SizedBox(height: 23),
          Container(
            height: 1,
            color: Colors.white.withValues(alpha: 0.08),
          ),
          const SizedBox(height: 17),
          LayoutBuilder(
            builder: (context, constraints) {
              final compact = constraints.maxWidth < 430;

              return Row(
                children: [
                  Expanded(
                    child: _personSummary(
                      firstName,
                      firstAmount,
                      money,
                    ),
                  ),
                  Container(
                    width: 1,
                    height: 42,
                    color: Colors.white.withValues(alpha: 0.10),
                  ),
                  Expanded(
                    child: Padding(
                      padding: EdgeInsets.only(left: compact ? 13 : 24),
                      child: _personSummary(
                        secondName,
                        secondAmount,
                        money,
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _personSummary(
    String name,
    double value,
    String Function(double) money,
  ) {
    return Row(
      children: [
        Icon(
          Icons.person_outline_rounded,
          color: AppColors.gold,
          size: 18,
        ),
        const SizedBox(width: 9),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                name,
                style: TextStyle(color: AppColors.muted, fontSize: 11),
              ),
              const SizedBox(height: 4),
              Text(
                money(value),
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: AppColors.text,
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
