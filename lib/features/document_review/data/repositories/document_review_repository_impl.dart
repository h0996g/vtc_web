import '../../domain/entities/verification_entity.dart';
import '../../domain/entities/verification_status.dart';
import '../../domain/repositories/document_review_repository.dart';
import '../datasources/document_review_remote_datasource.dart';
import '../models/verification_model.dart';
import '../models/verification_user_model.dart';

class DocumentReviewRepositoryImpl implements DocumentReviewRepository {
  DocumentReviewRepositoryImpl(this._dataSource);

  final DocumentReviewRemoteDataSource _dataSource;

  @override
  Future<List<VerificationUser>> getUsers({
    VerificationStatus? status,
  }) async {
    final data = await _dataSource.getUsers(status?.toApiValue);
    return data
        .map((e) => VerificationUserModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<List<VerificationEntity>> getUserDocuments(String userId) async {
    final data = await _dataSource.getByUser(userId);
    return data
        .map((e) => VerificationModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<VerificationEntity> review(
    String id,
    VerificationStatus status,
  ) async {
    final data = await _dataSource.review(id, status.toApiValue);
    return VerificationModel.fromJson(data);
  }
}
