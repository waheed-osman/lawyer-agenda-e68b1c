import 'package:flutter/material.dart';
import '../core/app_theme.dart';

class StatusBadge extends StatelessWidget {
  final String status;
  final String type; // 'case', 'hearing', 'deadline', 'task'

  const StatusBadge({
    super.key,
    required this.status,
    required this.type,
  });

  @override
  Widget build(BuildContext context) {
    Color bgColor;
    Color textColor;
    IconData? iconData;

    switch (type) {
      case 'case':
        if (status == 'متداولة' || status == 'Active') {
          bgColor = AppTheme.successGreen.withValues(alpha: 0.2);
          textColor = Colors.greenAccent;
          iconData = Icons.trending_up_rounded;
        } else if (status == 'محكومة' || status == 'Judged') {
          bgColor = AppTheme.infoBlue.withValues(alpha: 0.2);
          textColor = Colors.lightBlueAccent;
          iconData = Icons.gavel_rounded;
        } else if (status == 'معلقة' || status == 'Suspended') {
          bgColor = AppTheme.warningOrange.withValues(alpha: 0.2);
          textColor = Colors.orangeAccent;
          iconData = Icons.pause_circle_filled_rounded;
        } else {
          bgColor = AppTheme.secondarySteel.withValues(alpha: 0.2);
          textColor = AppTheme.textMuted;
          iconData = Icons.archive_rounded;
        }
        break;

      case 'hearing':
        if (status == 'حرجة' || status == 'Critical') {
          bgColor = AppTheme.dangerRed.withValues(alpha: 0.2);
          textColor = Colors.redAccent;
          iconData = Icons.warning_rounded;
        } else if (status == 'عاجلة' || status == 'Urgent') {
          bgColor = AppTheme.warningOrange.withValues(alpha: 0.2);
          textColor = Colors.orangeAccent;
          iconData = Icons.priority_high_rounded;
        } else {
          bgColor = AppTheme.primaryGold.withValues(alpha: 0.2);
          textColor = AppTheme.primaryGold;
          iconData = Icons.event_rounded;
        }
        break;

      case 'deadline':
        if (status == 'منتهي الصلاحية' || status == 'Expired') {
          bgColor = AppTheme.dangerRed.withValues(alpha: 0.2);
          textColor = Colors.redAccent;
          iconData = Icons.error_rounded;
        } else if (status == 'مكتمل' || status == 'Completed') {
          bgColor = AppTheme.successGreen.withValues(alpha: 0.2);
          textColor = Colors.greenAccent;
          iconData = Icons.check_circle_rounded;
        } else {
          bgColor = AppTheme.warningOrange.withValues(alpha: 0.2);
          textColor = Colors.orangeAccent;
          iconData = Icons.hourglass_top_rounded;
        }
        break;

      default:
        bgColor = AppTheme.secondarySteel.withValues(alpha: 0.2);
        textColor = AppTheme.onHero;
        iconData = Icons.info_rounded;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: textColor.withValues(alpha: 0.4)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (iconData != null) ...[
            Icon(iconData, size: 14, color: textColor),
            const SizedBox(width: 4),
          ],
          Text(
            status,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: textColor,
            ),
          ),
        ],
      ),
    );
  }
}
