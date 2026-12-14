import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../data/models/app_notification_model.dart';

class TypeBadge extends StatelessWidget {
  const TypeBadge({super.key, required this.type});

  final AppNotificationType type;

  @override
  Widget build(BuildContext context) {
    final (icon, color) = switch (type) {
      AppNotificationType.like => (Icons.favorite_rounded, AppColors.error),
      AppNotificationType.reply => (
        Icons.chat_bubble_rounded,
        AppColors.pacificBlue,
      ),
      AppNotificationType.follow => (
        Icons.person_add_alt_1_rounded,
        AppColors.khakiBeige,
      ),
    };
    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: AppColors.black,
        shape: BoxShape.circle,
        border: Border.all(color: color, width: 1.2),
      ),
      child: Icon(icon, size: 11, color: color),
    );
  }
}
