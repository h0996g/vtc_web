import '../../domain/entities/verification_entity.dart';
import '../../domain/entities/verification_status.dart';
import '../../domain/repositories/document_review_repository.dart';
import '../datasources/document_review_remote_datasource.dart';
import '../models/verification_model.dart';

class DocumentReviewRepositoryImpl implements DocumentReviewRepository {
  DocumentReviewRepositoryImpl(this._dataSource);

  final DocumentReviewRemoteDataSource _dataSource;

  VerificationEntity _parse(Map<String, dynamic> json) =>
      VerificationModel.fromJson(json);

  @override
  Future<List<VerificationEntity>> getAll({VerificationStatus? status}) async {
    final data = await _dataSource.getAll(status?.toApiValue);
    return data
        .map((e) => _parse(e as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<List<VerificationEntity>> getByUser(String userId) async {
    final data = await _dataSource.getByUser(userId);
    return data
        .map((e) => _parse(e as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<VerificationEntity> review(
    String id,
    VerificationStatus status,
  ) async {
    final data = await _dataSource.review(id, status.toApiValue);
    return _parse(data);
  }
}
