import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:fluttertoast/fluttertoast.dart';
import '../theme/app_colors.dart';

class CopyableCodeText extends StatelessWidget {
  const CopyableCodeText({super.key, required this.text, this.style});

  final String text;
  final TextStyle? style;

  Future<void> _copy() async {
    try {
      await Clipboard.setData(ClipboardData(text: text));
      Fluttertoast.showToast(
        msg: 'Code copied to clipboard',
        backgroundColor: const Color(0xFF10B981),
        textColor: Colors.white,
      );
    } catch (_) {
      Fluttertoast.showToast(
        msg: 'Failed to copy code',
        backgroundColor: const Color(0xFFEF4444),
        textColor: Colors.white,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: 'Copy',
      child: InkWell(
        onTap: _copy,
        borderRadius: BorderRadius.circular(4),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(text, style: style),
            const SizedBox(width: 6),
            Icon(Icons.copy, size: 14, color: AppColors.textSecondary),
          ],
        ),
      ),
    );
  }
}
