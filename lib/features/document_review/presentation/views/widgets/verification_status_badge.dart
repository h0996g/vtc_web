import 'package:flutter/material.dart';

import '../../../domain/entities/verification_status.dart';
import '../../extensions/verification_ui_extensions.dart';

/// Multi-status pill badge for a [VerificationStatus].
///
/// Styled like the shared `StatusBadge` (radius 20, translucent background,
/// colored text) but driven by the verification status enum.
class VerificationStatusBadge extends StatelessWidget {
  const VerificationStatusBadge({super.key, required this.status});

  final VerificationStatus status;

  @override
  Widget build(BuildContext context) {
    final color = status.color;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        status.label,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: color,
        ),
      ),
    );
  }
}
