import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fluttertoast/fluttertoast.dart';

import '../../domain/entities/verification_status.dart';
import '../../domain/repositories/document_review_repository.dart';
import 'document_review_state.dart';

class DocumentReviewCubit extends Cubit<DocumentReviewState> {
  DocumentReviewCubit(this._repository)
      : super(const DocumentReviewState.initial());

  final DocumentReviewRepository _repository;

  /// Loads all documents, honoring the currently applied [DocumentReviewState.filter].
  Future<void> loadDocuments() async {
    emit(state.copyWith(phase: DocumentReviewPhase.loading));
    try {
      final docs = await _repository.getAll(status: state.filter);
      emit(state.copyWith(
        phase: DocumentReviewPhase.loaded,
        documents: docs,
        error: null,
      ));
    } catch (e) {
      _emitError(_normalize(e));
    }
  }

  /// Sets the status filter and reloads. Pass `null` to clear the filter.
  Future<void> applyFilter(VerificationStatus? status) async {
    emit(state.copyWith(filter: status));
    await loadDocuments();
  }

  /// Reviews a document. [status] must be a reviewable value (not [pending]).
  Future<void> reviewDocument(String id, VerificationStatus status) async {
    if (status == VerificationStatus.pending) return;

    emit(state.copyWith(phase: DocumentReviewPhase.reviewing));
    try {
      final updated = await _repository.review(id, status);
      Fluttertoast.showToast(
        msg: 'Document marked "${status.label}".',
        backgroundColor: const Color(0xFF10B981),
        textColor: Colors.white,
      );
      emit(state.copyWith(
        phase: DocumentReviewPhase.reviewed,
        reviewed: updated,
      ));
      // Refresh the underlying list so it reflects the new status.
      await loadDocuments();
    } catch (e) {
      _emitError(_normalize(e));
    }
  }

  void _emitError(String message) {
    emit(state.copyWith(phase: DocumentReviewPhase.error, error: message));
    Fluttertoast.showToast(
      msg: message,
      backgroundColor: const Color(0xFFEF4444),
      textColor: Colors.white,
    );
  }

  String _normalize(Object e) =>
      e.toString().replaceFirst('Exception: ', '');
}
