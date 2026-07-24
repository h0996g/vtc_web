import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/device_type.dart';
import '../../../../core/utils/url_launcher_util.dart';
import '../../../../core/widgets/app_button.dart';
import '../../domain/entities/verification_entity.dart';
import '../../domain/entities/verification_status.dart';
import '../cubit/document_review_cubit.dart';
import '../cubit/document_review_state.dart';
import 'widgets/document_type_chip.dart';
import 'widgets/verification_status_badge.dart';

class DocumentReviewDetailPage extends StatefulWidget {
  const DocumentReviewDetailPage({super.key, required this.id});

  final String id;

  @override
  State<DocumentReviewDetailPage> createState() =>
      _DocumentReviewDetailPageState();
}

class _DocumentReviewDetailPageState extends State<DocumentReviewDetailPage> {
  @override
  void initState() {
    super.initState();
    // Ensure we have data loaded. If the list is empty (e.g. deep-link), fetch it.
    final cubit = context.read<DocumentReviewCubit>();
    if (cubit.state.documents.isEmpty && !cubit.state.isLoading) {
      cubit.loadDocuments();
    }
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = DeviceTypeQuery.isMobile(context);

    return BlocListener<DocumentReviewCubit, DocumentReviewState>(
      listenWhen: (prev, curr) =>
          curr.phase == DocumentReviewPhase.reviewed &&
          prev.phase != DocumentReviewPhase.reviewed,
      listener: (context, state) => context.pop(),
      child: SingleChildScrollView(
        padding: EdgeInsets.all(isMobile ? 16 : 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _header(context),
            const SizedBox(height: 24),
            BlocBuilder<DocumentReviewCubit, DocumentReviewState>(
              builder: (context, state) {
                final doc = _findDoc(state);
                if (doc == null) {
                  if (state.isError) {
                    return _ErrorView(message: state.error ?? 'Document not found');
                  }
                  return const Center(
                    child: Padding(
                      padding: EdgeInsets.all(48),
                      child: CircularProgressIndicator(color: AppColors.secondary),
                    ),
                  );
                }
                return _DetailBody(
                  doc: doc,
                  isReviewing: state.isReviewing,
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  VerificationEntity? _findDoc(DocumentReviewState state) {
    final reviewed = state.reviewed;
    if (reviewed != null && reviewed.id == widget.id) return reviewed;
    for (final doc in state.documents) {
      if (doc.id == widget.id) return doc;
    }
    return null;
  }

  Widget _header(BuildContext context) {
    return Row(
      children: [
        IconButton(
          onPressed: () => context.pop(),
          icon: const Icon(Icons.arrow_back_ios_new, size: 18),
          style: IconButton.styleFrom(
            backgroundColor: AppColors.cardBackground,
            side: const BorderSide(color: AppColors.accent),
          ),
        ),
        const SizedBox(width: 16),
        const Text(
          'Review Document',
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w700,
            color: Colors.white,
          ),
        ),
      ],
    );
  }
}

class _DetailBody extends StatelessWidget {
  const _DetailBody({required this.doc, required this.isReviewing});

  final VerificationEntity doc;
  final bool isReviewing;

  @override
  Widget build(BuildContext context) {
    final isMobile = DeviceTypeQuery.isMobile(context);

    return Container(
      constraints: const BoxConstraints(maxWidth: 720),
      padding: EdgeInsets.all(isMobile ? 16 : 24),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.accent),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _DriverHeader(doc: doc),
          const SizedBox(height: 20),
          _DocumentPreview(url: doc.documentUrl),
          const SizedBox(height: 20),
          _ReviewMeta(doc: doc),
          const SizedBox(height: 24),
          _ActionRow(
            doc: doc,
            isReviewing: isReviewing,
          ),
        ],
      ),
    );
  }
}

class _DriverHeader extends StatelessWidget {
  const _DriverHeader({required this.doc});

  final VerificationEntity doc;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 12,
      runSpacing: 12,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        const CircleAvatar(
          radius: 22,
          backgroundColor: AppColors.accent,
          child: Icon(Icons.person, color: AppColors.secondary),
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              doc.user.fullName,
              style: const TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              doc.user.email,
              style: const TextStyle(fontSize: 13, color: AppColors.textSecondary),
            ),
          ],
        ),
        const SizedBox(width: 8),
        DocumentTypeChip(type: doc.documentType),
        VerificationStatusBadge(status: doc.status),
      ],
    );
  }
}

class _DocumentPreview extends StatelessWidget {
  const _DocumentPreview({required this.url});

  final String url;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(10),
      child: Container(
        color: Colors.black,
        constraints: const BoxConstraints(maxHeight: 420),
        width: double.infinity,
        child: InteractiveViewer(
          boundaryMargin: const EdgeInsets.all(20),
          minScale: 0.8,
          maxScale: 4,
          child: Image.network(
            url,
            fit: BoxFit.contain,
            loadingBuilder: (context, child, progress) {
              if (progress == null) return child;
              return const SizedBox(
                height: 420,
                child: Center(
                  child: CircularProgressIndicator(color: AppColors.secondary),
                ),
              );
            },
            errorBuilder: (context, error, stack) => SizedBox(
              height: 220,
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.broken_image_outlined,
                        size: 40, color: AppColors.textSecondary),
                    const SizedBox(height: 8),
                    const Text(
                      'Could not load preview',
                      style: TextStyle(color: AppColors.textSecondary),
                    ),
                    const SizedBox(height: 8),
                    TextButton.icon(
                      onPressed: () => openInNewTab(url),
                      icon: const Icon(Icons.open_in_new, size: 18),
                      label: const Text('Open original'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ReviewMeta extends StatelessWidget {
  const _ReviewMeta({required this.doc});

  final VerificationEntity doc;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 24,
      runSpacing: 8,
      children: [
        _MetaItem(
          label: 'Reviewed by',
          value: doc.reviewedBy ?? '—',
        ),
        _MetaItem(
          label: 'Reviewed at',
          value: doc.reviewedAt != null
              ? DateFormat('dd MMM yyyy, HH:mm')
                  .format(doc.reviewedAt!.toLocal())
              : '—',
        ),
      ],
    );
  }
}

class _MetaItem extends StatelessWidget {
  const _MetaItem({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
        ),
        const SizedBox(height: 2),
        Text(value, style: const TextStyle(fontSize: 14, color: Colors.white)),
      ],
    );
  }
}

class _ActionRow extends StatelessWidget {
  const _ActionRow({required this.doc, required this.isReviewing});

  final VerificationEntity doc;
  final bool isReviewing;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'Set status',
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: AppColors.textSecondary,
          ),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            _ReviewAction(
              label: 'Mark Under Review',
              icon: Icons.visibility_outlined,
              color: const Color(0xFF3B82F6),
              filled: false,
              status: VerificationStatus.underReview,
              doc: doc,
              isReviewing: isReviewing,
            ),
            _ReviewAction(
              label: 'Approve',
              icon: Icons.check_circle_outline,
              color: AppColors.success,
              filled: true,
              status: VerificationStatus.approved,
              doc: doc,
              isReviewing: isReviewing,
            ),
            _ReviewAction(
              label: 'Reject',
              icon: Icons.cancel_outlined,
              color: AppColors.error,
              filled: false,
              status: VerificationStatus.rejected,
              doc: doc,
              isReviewing: isReviewing,
            ),
            _ReviewAction(
              label: 'Request Resubmit',
              icon: Icons.refresh,
              color: const Color(0xFF8B5CF6),
              filled: false,
              status: VerificationStatus.resubmit,
              doc: doc,
              isReviewing: isReviewing,
            ),
          ],
        ),
        if (isReviewing)
          const Padding(
            padding: EdgeInsets.only(top: 16),
            child: Center(
              child: SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: AppColors.secondary,
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// A single review-status action button, styled by [color] / [filled].
class _ReviewAction extends StatelessWidget {
  const _ReviewAction({
    required this.label,
    required this.icon,
    required this.color,
    required this.filled,
    required this.status,
    required this.doc,
    required this.isReviewing,
  });

  final String label;
  final IconData icon;
  final Color color;
  final bool filled;
  final VerificationStatus status;
  final VerificationEntity doc;
  final bool isReviewing;

  @override
  Widget build(BuildContext context) {
    final disabled = isReviewing || doc.status == status;
    final child = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 18, color: filled ? Colors.white : color),
        const SizedBox(width: 8),
        Text(
          label,
          style: TextStyle(color: filled ? Colors.white : color),
        ),
      ],
    );

    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(10),
    );
    final padding = const EdgeInsets.symmetric(horizontal: 18, vertical: 12);

    return SizedBox(
      child: filled
          ? ElevatedButton(
              onPressed: disabled ? null : () => _submit(context),
              style: ElevatedButton.styleFrom(
                backgroundColor: color,
                disabledBackgroundColor: color.withValues(alpha: 0.4),
                foregroundColor: Colors.white,
                shape: shape,
                padding: padding,
              ),
              child: child,
            )
          : OutlinedButton(
              onPressed: disabled ? null : () => _submit(context),
              style: OutlinedButton.styleFrom(
                foregroundColor: color,
                side: BorderSide(color: color.withValues(alpha: 0.6)),
                shape: shape,
                padding: padding,
              ),
              child: child,
            ),
    );
  }

  void _submit(BuildContext context) {
    context.read<DocumentReviewCubit>().reviewDocument(doc.id, status);
  }
}

class _ErrorView extends StatelessWidget {
  const _ErrorView({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.error_outline, size: 48, color: AppColors.error),
          const SizedBox(height: 12),
          Text(message, style: const TextStyle(color: AppColors.error)),
          const SizedBox(height: 16),
          AppButton(
            label: 'Back',
            onPressed: () => context.pop(),
            isOutlined: true,
          ),
        ],
      ),
    );
  }
}
