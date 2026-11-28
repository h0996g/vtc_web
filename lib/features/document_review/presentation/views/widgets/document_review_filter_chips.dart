import 'package:flutter/material.dart';

import '../../../../../core/theme/app_colors.dart';
import '../../../domain/entities/verification_status.dart';
import '../../extensions/verification_ui_extensions.dart';

/// Row of status filter chips for the document review list.
///
/// `null` represents "All"; each [VerificationStatus] filters by that status.
class DocumentReviewFilterChips extends StatelessWidget {
  const DocumentReviewFilterChips({
    super.key,
    required this.selected,
    required this.onSelected,
  });

  final VerificationStatus? selected;
  final void Function(VerificationStatus? status) onSelected;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 40,
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: [
          _chip(label: 'All', isSelected: selected == null, onTap: () => onSelected(null)),
          const SizedBox(width: 8),
          for (final status in VerificationStatus.values) ...[
            _chip(
              label: status.label,
              color: status.color,
              isSelected: selected == status,
              onTap: () => onSelected(status),
            ),
            const SizedBox(width: 8),
          ],
        ],
      ),
    );
  }

  Widget _chip({
    required String label,
    required bool isSelected,
    required VoidCallback onTap,
    Color? color,
  }) {
    final active = color ?? AppColors.secondary;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? active.withValues(alpha: 0.18) : AppColors.cardBackground,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? active : AppColors.accent,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
            color: isSelected ? active : AppColors.textSecondary,
          ),
        ),
      ),
    );
  }
}
