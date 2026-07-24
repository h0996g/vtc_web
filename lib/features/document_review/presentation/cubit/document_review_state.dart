import 'package:equatable/equatable.dart';

import '../../domain/entities/verification_entity.dart';
import '../../domain/entities/verification_status.dart';

/// Lifecycle phase of the document review screen.
enum DocumentReviewPhase {
  initial,
  loading,
  loaded,
  reviewing,
  reviewed,
  error,
}

/// Single concrete state class for the document review feature.
///
/// The current lifecycle is exposed via [phase]; [documents] holds the loaded
/// list, [filter] the active status filter, [reviewed] the most recently
/// reviewed document, and [error] an optional error message.
class DocumentReviewState extends Equatable {
  const DocumentReviewState({
    this.phase = DocumentReviewPhase.initial,
    this.documents = const [],
    this.filter,
    this.reviewed,
    this.error,
  });

  final DocumentReviewPhase phase;
  final List<VerificationEntity> documents;
  final VerificationStatus? filter;
  final VerificationEntity? reviewed;
  final String? error;

  const DocumentReviewState.initial()
      : phase = DocumentReviewPhase.initial,
        documents = const [],
        filter = null,
        reviewed = null,
        error = null;

  DocumentReviewState copyWith({
    DocumentReviewPhase? phase,
    List<VerificationEntity>? documents,
    Object? filter = _sentinel,
    Object? reviewed = _sentinel,
    String? error,
  }) {
    return DocumentReviewState(
      phase: phase ?? this.phase,
      documents: documents ?? this.documents,
      filter: identical(filter, _sentinel) ? this.filter : filter as VerificationStatus?,
      reviewed: identical(reviewed, _sentinel) ? this.reviewed : reviewed as VerificationEntity?,
      error: error ?? this.error,
    );
  }

  bool get isLoading => phase == DocumentReviewPhase.loading;
  bool get isReviewing => phase == DocumentReviewPhase.reviewing;
  bool get isError => phase == DocumentReviewPhase.error;
  bool get isLoaded => phase == DocumentReviewPhase.loaded;

  @override
  List<Object?> get props => [phase, documents, filter, reviewed, error];
}

const Object _sentinel = Object();
