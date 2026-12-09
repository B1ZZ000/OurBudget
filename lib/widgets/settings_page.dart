import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import 'stat_card.dart';

class SettingsPage extends StatelessWidget {
  final String? currentUserId;
  final List<Map<String, dynamic>> householdProfiles;
  final VoidCallback onEditProfile;

  const SettingsPage({
    super.key,
    required this.currentUserId,
    required this.householdProfiles,
    required this.onEditProfile,
  });

  @override
  Widget build(BuildContext context) {
    final myProfile = householdProfiles
        .where(
          (profile) => profile['user_id'] == currentUserId,
        )
        .toList();

    final myName = myProfile.isNotEmpty
        ? myProfile.first['display_name'] as String
        : 'Участник';

    final myGender = myProfile.isNotEmpty
        ? myProfile.first['gender'] as String
        : 'Не указан';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Мой профиль',
          style: TextStyle(
            color: AppColors.text,
            fontSize: 18,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 14),
        StatCard(
          myName,
          myGender,
          'Ваш профиль в общей книге',
          Icons.person_outline_rounded,
        ),
        const SizedBox(height: 12),
        _settingsButton(
          Icons.edit_outlined,
          'Изменить профиль',
          'Имя и пол',
          onEditProfile,
        ),
        const SizedBox(height: 26),
        Text(
          'Участники книги',
          style: TextStyle(
            color: AppColors.text,
            fontSize: 18,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 14),
        ...householdProfiles.map((profile) {
          final isMe = profile['user_id'] == currentUserId;

          return _settingsButton(
            Icons.person_outline_rounded,
            profile['display_name'] as String,
            isMe ? 'Это вы' : 'Участник общей книги',
            null,
          );
        }),
      ],
    );
  }

  Widget _settingsButton(
    IconData icon,
    String title,
    String subtitle,
    VoidCallback? onTap,
  ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 9),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: AppColors.line),
      ),
      child: ListTile(
        leading: Icon(icon, color: AppColors.gold),
        title: Text(
          title,
          style: TextStyle(color: AppColors.text),
        ),
        subtitle: Text(
          subtitle,
          style: TextStyle(color: AppColors.muted),
        ),
        trailing: onTap == null
            ? null
            : Icon(
                Icons.chevron_right_rounded,
                color: AppColors.muted,
              ),
        onTap: onTap,
      ),
    );
  }
}
