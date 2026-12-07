import 'package:flutter/material.dart';
import '../app/theme.dart';

class StatusBadge extends StatelessWidget {
  final String status;
  final double fontSize;
  final bool showIcon;

  const StatusBadge({
    super.key,
    required this.status,
    this.fontSize = 11,
    this.showIcon = true,
  });

  @override
  Widget build(BuildContext context) {
    Color bg;
    Color fg;
    Color border;
    IconData icon;
    String label = status.toUpperCase();

    switch (label) {
      case 'HADIR':
        bg = AppTheme.successBg;
        fg = AppTheme.success;
        border = AppTheme.successBorder;
        icon = Icons.check_circle_rounded;
        label = 'HADIR';
        break;
      case 'APPROVED':
        bg = AppTheme.successBg;
        fg = AppTheme.success;
        border = AppTheme.successBorder;
        icon = Icons.verified_rounded;
        label = 'DISETUJUI';
        break;
      case 'TERLAMBAT':
        bg = AppTheme.warningBg;
        fg = AppTheme.warning;
        border = AppTheme.warningBorder;
        icon = Icons.alarm_rounded;
        label = 'TERLAMBAT';
        break;
      case 'REJECTED':
        bg = AppTheme.errorBg;
        fg = AppTheme.error;
        border = AppTheme.errorBorder;
        icon = Icons.cancel_rounded;
        label = 'DITOLAK';
        break;
      case 'PENDING':
        bg = AppTheme.infoBg;
        fg = AppTheme.info;
        border = AppTheme.infoBorder;
        icon = Icons.hourglass_top_rounded;
        label = 'MENUNGGU';
        break;
      case 'BELUM_ABSEN':
        bg = const Color(0xFFF1F5F9);
        fg = AppTheme.textSecondary;
        border = AppTheme.border;
        icon = Icons.pending_actions_rounded;
        label = 'BELUM ABSEN';
        break;
      default:
        bg = const Color(0xFFF1F5F9);
        fg = AppTheme.textSecondary;
        border = AppTheme.border;
        icon = Icons.info_outline_rounded;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: border, width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          if (showIcon) ...[
            Icon(icon, size: fontSize + 2, color: fg),
            const SizedBox(width: 4),
          ],
          Text(
            label,
            style: TextStyle(
              color: fg,
              fontSize: fontSize,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.3,
            ),
          ),
        ],
      ),
    );
  }
}
