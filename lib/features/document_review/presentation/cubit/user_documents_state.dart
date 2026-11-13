import 'package:equatable/equatable.dart';

import '../../domain/entities/verification_entity.dart';

/// State of the per-user documents screen (one user's verification
/// documents and the review actions performed on them).
sealed class UserDocumentsState extends Equatable {
  const UserDocumentsState();

  /// The user's documents; empty while none are loaded.
  List<VerificationEntity> get documents => switch (this) {
        UserDocumentsLoaded(:final documents) => documents,
        UserDocumentsReviewing(:final documents) => documents,
        _ => const [],
      };
}

class UserDocumentsInitial extends UserDocumentsState {
  const UserDocumentsInitial();

  @override
  List<Object?> get props => [];
}

class UserDocumentsLoading extends UserDocumentsState {
  const UserDocumentsLoading();

  @override
  List<Object?> get props => [];
}

class UserDocumentsLoaded extends UserDocumentsState {
  const UserDocumentsLoaded({required this.documents});

  @override
  final List<VerificationEntity> documents;

  @override
  List<Object?> get props => [documents];
}

/// A review request is in flight for the document with [targetId]; the
/// documents stay visible so the page doesn't flash a spinner.
class UserDocumentsReviewing extends UserDocumentsState {
  const UserDocumentsReviewing({
    required this.documents,
    required this.targetId,
  });

  @override
  final List<VerificationEntity> documents;
  final String targetId;

  @override
  List<Object?> get props => [documents, targetId];
}

class UserDocumentsError extends UserDocumentsState {
  const UserDocumentsError(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}
