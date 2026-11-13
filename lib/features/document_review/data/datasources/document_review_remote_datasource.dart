import '../../../../core/constants/api_const.dart';
import '../../../../core/network/vtc_dio.dart';

class DocumentReviewRemoteDataSource {
  /// Returns the distinct users who have submitted verification documents,
  /// optionally filtered to users having a document with `status`
  /// (raw API value, e.g. `'PENDING'`).
  Future<List<dynamic>> getUsers(String? statusApiValue) async {
    final response = await VtcDio.get(
      path: ApiConst.documentsAdmin,
      queryParameters:
          statusApiValue == null ? null : {'status': statusApiValue},
    );
    return response.data as List<dynamic>;
  }

  /// Returns the verification documents submitted by [userId].
  Future<List<dynamic>> getByUser(String userId) async {
    final response = await VtcDio.get(
      path: ApiConst.documentsAdminByUser(userId),
    );
    return response.data as List<dynamic>;
  }

  /// Reviews a document, setting its `status` (raw API value, never `PENDING`).
  Future<Map<String, dynamic>> review(
    String id,
    String statusApiValue,
  ) async {
    final response = await VtcDio.put(
      path: ApiConst.documentReview(id),
      data: {'status': statusApiValue},
    );
    return response.data as Map<String, dynamic>;
  }
}
