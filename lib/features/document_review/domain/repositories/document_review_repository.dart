import '../entities/verification_entity.dart';
import '../entities/verification_status.dart';

abstract class DocumentReviewRepository {
  /// Lists all verification documents, optionally filtered by [status].
  Future<List<VerificationEntity>> getAll({VerificationStatus? status});

  /// Lists the verification documents for a specific user.
  Future<List<VerificationEntity>> getByUser(String userId);

  /// Reviews a document, setting its [status]. [status] must not be [pending].
  Future<VerificationEntity> review(String id, VerificationStatus status);
}
