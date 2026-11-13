import 'package:equatable/equatable.dart';

import '../../domain/entities/verification_entity.dart';
import '../../domain/entities/verification_status.dart';

/// Base state for the document review list screen.
///
/// Carries the active status [filter] so the filter chips stay coherent
/// across every lifecycle state.
sealed class DocumentReviewState extends Equatable {
  const DocumentReviewState({this.filter});

  final VerificationStatus? filter;

  @override
  List<Object?> get props => [filter];
}

class DocumentReviewInitial extends DocumentReviewState {
  const DocumentReviewInitial() : super(filter: null);
}

class DocumentReviewLoading extends DocumentReviewState {
  const DocumentReviewLoading({super.filter});
}

/// The distinct users who submitted verification documents are loaded.
class DocumentReviewLoaded extends DocumentReviewState {
  const DocumentReviewLoaded({required this.users, super.filter});

  final List<VerificationUser> users;

  @override
  List<Object?> get props => [users, filter];
}

class DocumentReviewError extends DocumentReviewState {
  const DocumentReviewError(this.message, {super.filter});

  final String message;

  @override
  List<Object?> get props => [message, filter];
}
