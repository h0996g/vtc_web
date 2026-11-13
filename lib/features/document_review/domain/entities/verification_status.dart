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
}
