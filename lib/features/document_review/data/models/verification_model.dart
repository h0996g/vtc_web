import '../../../../core/constants/api_const.dart';
import '../../domain/entities/verification_entity.dart';
import '../../domain/entities/verification_status.dart';

class VerificationModel extends VerificationEntity {
  const VerificationModel({
    required super.id,
    required super.userId,
    required super.documentType,
    required super.documentUrl,
    required super.status,
    required super.user,
    super.reviewedBy,
    super.reviewedAt,
  });

  factory VerificationModel.fromJson(Map<String, dynamic> json) {
    final userJson = (json['user'] as Map<String, dynamic>?) ?? const {};
    return VerificationModel(
      id: json['id'] as String,
      userId: json['userId'] as String,
      documentType: DocumentType.fromApi(json['documentType'] as String?),
      documentUrl: ApiConst.resolveUrl(json['documentUrl'] as String),
      status: VerificationStatus.fromApi(json['status'] as String?),
      reviewedBy: json['reviewedBy'] as String?,
      reviewedAt: json['reviewedAt'] == null
          ? null
          : DateTime.tryParse(json['reviewedAt'] as String),
      user: VerificationUser(
        id: userJson['id'] as String? ?? json['userId'] as String,
        firstName: userJson['firstName'] as String? ?? '',
        lastName: userJson['lastName'] as String? ?? '',
        email: userJson['email'] as String? ?? '',
      ),
    );
  }
}
