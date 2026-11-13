import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../domain/entities/verification_status.dart';

/// UI mapping (label, color, icon) for the verification domain enums.
///
/// Kept here rather than on the enums themselves so the domain layer stays
/// pure Dart; import this extension wherever a status or document type is
/// rendered.
extension VerificationStatusUi on VerificationStatus {
  /// Human-readable label (e.g. "Under Review").
  String get label {
    switch (this) {
      case VerificationStatus.pending:
        return 'Pending';
      case VerificationStatus.underReview:
        return 'Under Review';
      case VerificationStatus.approved:
        return 'Approved';
      case VerificationStatus.rejected:
        return 'Rejected';
      case VerificationStatus.resubmit:
        return 'Resubmit';
    }
  }

  /// Color used for status badges and filter chips.
  Color get color {
    switch (this) {
      case VerificationStatus.pending:
        return AppColors.secondary;
      case VerificationStatus.underReview:
        return const Color(0xFF3B82F6); // blue
      case VerificationStatus.approved:
        return AppColors.success;
      case VerificationStatus.rejected:
        return AppColors.error;
      case VerificationStatus.resubmit:
        return const Color(0xFF8B5CF6); // violet
    }
  }
}

extension DocumentTypeUi on DocumentType {
  /// Human-readable label (e.g. "Driver License").
  String get label {
    switch (this) {
      case DocumentType.idCard:
        return 'ID Card';
      case DocumentType.driverLicense:
        return 'Driver License';
      case DocumentType.insurance:
        return 'Insurance';
    }
  }

  IconData get icon {
    switch (this) {
      case DocumentType.idCard:
        return Icons.badge_outlined;
      case DocumentType.driverLicense:
        return Icons.drive_eta_outlined;
      case DocumentType.insurance:
        return Icons.shield_outlined;
    }
  }
}
