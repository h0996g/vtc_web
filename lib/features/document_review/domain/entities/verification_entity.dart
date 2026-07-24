import 'package:equatable/equatable.dart';

import 'verification_status.dart';

/// Minimal user info embedded in a [VerificationEntity].
class VerificationUser extends Equatable {
  const VerificationUser({
    required this.id,
    required this.firstName,
    required this.lastName,
    required this.email,
  });

  final String id;
  final String firstName;
  final String lastName;
  final String email;

  String get fullName => '$firstName $lastName'.trim();

  @override
  List<Object?> get props => [id, firstName, lastName, email];
}

/// A driver verification document under admin review.
class VerificationEntity extends Equatable {
  const VerificationEntity({
    required this.id,
    required this.userId,
    required this.documentType,
    required this.documentUrl,
    required this.status,
    required this.user,
    this.reviewedBy,
    this.reviewedAt,
  });

  final String id;
  final String userId;
  final DocumentType documentType;
  final String documentUrl;
  final VerificationStatus status;
  final VerificationUser user;

  /// Admin who last reviewed the document (null until reviewed).
  final String? reviewedBy;

  /// Timestamp of the last review (null until reviewed).
  final DateTime? reviewedAt;

  @override
  List<Object?> get props => [
        id,
        userId,
        documentType,
        documentUrl,
        status,
        user,
        reviewedBy,
        reviewedAt,
      ];
}
