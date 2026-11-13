import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fluttertoast/fluttertoast.dart';

import '../../domain/entities/verification_entity.dart';
import '../../domain/entities/verification_status.dart';
import '../../domain/repositories/document_review_repository.dart';
import '../extensions/verification_ui_extensions.dart';
import 'user_documents_state.dart';

/// Loads one user's verification documents and hosts the review actions
/// performed on them. Created per route (see the router's BlocProvider).
class UserDocumentsCubit extends Cubit<UserDocumentsState> {
  UserDocumentsCubit(this._repository) : super(const UserDocumentsInitial());

  final DocumentReviewRepository _repository;

  /// Loads the verification documents submitted by [userId].
  Future<void> loadDocuments(String userId) async {
    emit(const UserDocumentsLoading());
    try {
      final documents = await _repository.getUserDocuments(userId);
      emit(UserDocumentsLoaded(documents: documents));
    } catch (e) {
      final message = _normalize(e);
      emit(UserDocumentsError(message));
      _showErrorToast(message);
    }
  }

  /// Reviews a document. [status] must be one of
  /// [VerificationStatus.reviewable] (the API rejects `PENDING`).
  Future<void> reviewDocument(String id, VerificationStatus status) async {
    if (!VerificationStatus.reviewable.contains(status)) return;

    final documents = state.documents;
    emit(UserDocumentsReviewing(documents: documents, targetId: id));
    try {
      final updated = await _repository.review(id, status);
      Fluttertoast.showToast(
        msg: 'Document marked as ${status.label}',
        backgroundColor: const Color(0xFF10B981),
        textColor: Colors.white,
      );
      // Stay on the page — the admin can review the user's remaining docs.
      emit(UserDocumentsLoaded(
        documents: _replaceDocument(documents, updated),
      ));
    } catch (e) {
      // Only the action failed — the loaded documents are still valid.
      emit(UserDocumentsLoaded(documents: documents));
      _showErrorToast(_normalize(e));
    }
  }

  List<VerificationEntity> _replaceDocument(
    List<VerificationEntity> documents,
    VerificationEntity updated,
  ) =>
      documents
          .map((doc) => doc.id == updated.id ? updated : doc)
          .toList(growable: false);

  void _showErrorToast(String message) => Fluttertoast.showToast(
        msg: message,
        backgroundColor: const Color(0xFFEF4444),
        textColor: Colors.white,
      );

  String _normalize(Object e) => e.toString().replaceFirst('Exception: ', '');
}
