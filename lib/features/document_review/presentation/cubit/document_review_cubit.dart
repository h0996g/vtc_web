import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fluttertoast/fluttertoast.dart';

import '../../domain/entities/verification_status.dart';
import '../../domain/repositories/document_review_repository.dart';
import 'document_review_state.dart';

/// Manages the document review list screen: the distinct users who have
/// submitted verification documents, with an optional status filter.
///
/// Reviewing an individual document happens on the per-user screen, driven
/// by [UserDocumentsCubit].
class DocumentReviewCubit extends Cubit<DocumentReviewState> {
  DocumentReviewCubit(this._repository) : super(const DocumentReviewInitial());

  final DocumentReviewRepository _repository;

  /// Loads the distinct submitters, optionally filtered by [status].
  Future<void> loadUsers({VerificationStatus? status}) async {
    emit(DocumentReviewLoading(filter: status));
    try {
      final users = await _repository.getUsers(status: status);
      emit(DocumentReviewLoaded(users: users, filter: status));
    } catch (e) {
      final message = _normalize(e);
      emit(DocumentReviewError(message, filter: status));
      _showErrorToast(message);
    }
  }

  /// Applies a status filter and reloads. Pass `null` for "All".
  Future<void> applyFilter(VerificationStatus? status) =>
      loadUsers(status: status);

  void _showErrorToast(String message) => Fluttertoast.showToast(
        msg: message,
        backgroundColor: const Color(0xFFEF4444),
        textColor: Colors.white,
      );

  String _normalize(Object e) => e.toString().replaceFirst('Exception: ', '');
}
