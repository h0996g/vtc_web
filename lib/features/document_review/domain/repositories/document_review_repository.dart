import '../entities/verification_entity.dart';
import '../entities/verification_status.dart';

abstract class DocumentReviewRepository {
  /// Lists the distinct users who have submitted verification documents,
  /// optionally filtered to users having a document with [status].
  Future<List<VerificationUser>> getUsers({VerificationStatus? status});

  /// Lists the verification documents submitted by [userId].
  Future<List<VerificationEntity>> getUserDocuments(String userId);

  /// Reviews a document, setting its [status]. [status] must not be [pending].
  Future<VerificationEntity> review(String id, VerificationStatus status);
}
