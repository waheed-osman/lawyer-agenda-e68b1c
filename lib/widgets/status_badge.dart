import 'package:flutter/material.dart';
import '../core/app_theme.dart';

class StatusBadge extends StatelessWidget {
  final String status;
  final String type; // 'case', 'hearing', 'deadline'

  const StatusBadge({
    super.key,
    required this.status,
    required this.type,
  });

  @override
  Widget build(BuildContext context) {
    Color bg;
    Color fg;

    switch (status) {
      // Case statuses & Hearing types
      case 'متداولة':
      case 'مرافعة':
        bg = AppTheme.infoBlue.withValues(alpha: 0.2);
        fg = AppTheme.infoBlue;
        break;
      case 'حكم':
      case 'أحكام':
      case 'حرجة':
        bg = AppTheme.dangerRed.withValues(alpha: 0.2);
        fg = AppTheme.dangerRed;
        break;
      case 'تأجيل لإعلان':
      case 'مؤجلة':
        bg = AppTheme.warningOrange.withValues(alpha: 0.2);
        fg = AppTheme.warningOrange;
        break;
      case 'خبراء':
        bg = Colors.purple.withValues(alpha: 0.2);
        fg = Colors.purpleAccent;
        break;
      case 'تحقيق':
        bg = Colors.teal.withValues(alpha: 0.2);
        fg = Colors.tealAccent;
        break;
      case 'موعد':
        bg = Colors.brown.withValues(alpha: 0.2);
        fg = Colors.brown;
        break;
      case 'تقديم على شهادة':
        bg = Colors.deepOrange.withValues(alpha: 0.2);
        fg = Colors.deepOrangeAccent;
        break;
      case 'معارضة':
        bg = Colors.redAccent.withValues(alpha: 0.2);
        fg = Colors.redAccent;
        break;
      case 'استئناف':
        bg = Colors.deepPurple.withValues(alpha: 0.2);
        fg = Colors.deepPurpleAccent;
        break;
      case 'نقض':
        bg = Colors.red.shade900.withValues(alpha: 0.3);
        fg = Colors.red;
        break;
      case 'محكومة':
      case 'مكتسبة':
      case 'مكتمل':
        bg = AppTheme.successGreen.withValues(alpha: 0.2);
        fg = AppTheme.successGreen;
        break;
      case 'معلقة':
        bg = Colors.amber.withValues(alpha: 0.2);
        fg = Colors.amber;
        break;
      case 'أرشيفية':
        bg = AppTheme.secondarySteel.withValues(alpha: 0.2);
        fg = AppTheme.textMuted;
        break;
      default:
        bg = AppTheme.primaryGold.withValues(alpha: 0.2);
        fg = AppTheme.primaryGold;
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: fg.withValues(alpha: 0.4)),
      ),
      child: Text(
        status,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.bold,
          color: fg,
        ),
      ),
    );
  }
}
