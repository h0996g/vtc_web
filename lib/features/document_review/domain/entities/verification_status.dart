import 'package:flutter/material.dart';

/// Status of a driver verification document.
///
/// Mirrors the API enum `PENDING | UNDER_REVIEW | APPROVED | REJECTED | RESUBMIT`.
enum VerificationStatus {
  pending,
  underReview,
  approved,
  rejected,
  resubmit;

  /// Parses the raw API string (e.g. `'UNDER_REVIEW'`) into the enum.
  /// Falls back to [pending] for unknown values.
  static VerificationStatus fromApi(String? value) {
    switch (value?.toUpperCase()) {
      case 'PENDING':
        return VerificationStatus.pending;
      case 'UNDER_REVIEW':
        return VerificationStatus.underReview;
      case 'APPROVED':
        return VerificationStatus.approved;
      case 'REJECTED':
        return VerificationStatus.rejected;
      case 'RESUBMIT':
        return VerificationStatus.resubmit;
      default:
        return VerificationStatus.pending;
    }
  }

  /// Serializes back to the API string (`'UNDER_REVIEW'`, …).
  String get toApiValue {
    switch (this) {
      case VerificationStatus.pending:
        return 'PENDING';
      case VerificationStatus.underReview:
        return 'UNDER_REVIEW';
      case VerificationStatus.approved:
        return 'APPROVED';
      case VerificationStatus.rejected:
        return 'REJECTED';
      case VerificationStatus.resubmit:
        return 'RESUBMIT';
    }
  }

  /// Human-readable label for the UI (e.g. "Under Review").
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

  /// Color used for status badges / filter chips.
  Color get color {
    switch (this) {
      case VerificationStatus.pending:
        return const Color(0xFFFFC000); // amber — matches AppColors.secondary
      case VerificationStatus.underReview:
        return const Color(0xFF3B82F6); // blue
      case VerificationStatus.approved:
        return const Color(0xFF4CAF50); // green — AppColors.success
      case VerificationStatus.rejected:
        return const Color(0xFFE53E3E); // red — AppColors.error
      case VerificationStatus.resubmit:
        return const Color(0xFF8B5CF6); // violet
    }
  }

  /// Statuses an admin may set during review (`PENDING` is excluded by the API).
  static const List<VerificationStatus> reviewable = [
    VerificationStatus.underReview,
    VerificationStatus.approved,
    VerificationStatus.rejected,
    VerificationStatus.resubmit,
  ];
}

/// Type of an uploaded verification document.
///
/// Mirrors the API enum `ID_CARD | DRIVER_LICENSE | INSURANCE`.
enum DocumentType {
  idCard,
  driverLicense,
  insurance;

  static DocumentType fromApi(String? value) {
    switch (value?.toUpperCase()) {
      case 'ID_CARD':
        return DocumentType.idCard;
      case 'DRIVER_LICENSE':
        return DocumentType.driverLicense;
      case 'INSURANCE':
        return DocumentType.insurance;
      default:
        return DocumentType.idCard;
    }
  }

  String get toApiValue {
    switch (this) {
      case DocumentType.idCard:
        return 'ID_CARD';
      case DocumentType.driverLicense:
        return 'DRIVER_LICENSE';
      case DocumentType.insurance:
        return 'INSURANCE';
    }
  }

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
