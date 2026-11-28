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
import '../cubit/user_documents_cubit.dart';
import '../cubit/user_documents_state.dart';
import '../extensions/verification_ui_extensions.dart';
import 'widgets/document_type_chip.dart';
import 'widgets/verification_status_badge.dart';

/// Shows all verification documents submitted by one driver, each with its
/// own preview and review actions (`GET /docs/admin/{userId}`).
class DocumentReviewDetailPage extends StatefulWidget {
  const DocumentReviewDetailPage({super.key, required this.userId});

  final String userId;

  @override
  State<DocumentReviewDetailPage> createState() =>
      _DocumentReviewDetailPageState();
}

class _DocumentReviewDetailPageState extends State<DocumentReviewDetailPage> {
  @override
  void initState() {
    super.initState();
    context.read<UserDocumentsCubit>().loadDocuments(widget.userId);
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = DeviceTypeQuery.isMobile(context);

    return SingleChildScrollView(
      padding: EdgeInsets.all(isMobile ? 16 : 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _header(context),
          const SizedBox(height: 24),
          BlocBuilder<UserDocumentsCubit, UserDocumentsState>(
            builder: (context, state) {
              return switch (state) {
                UserDocumentsInitial() || UserDocumentsLoading() =>
                  const _LoadingView(),
                UserDocumentsError(:final message) => _ErrorView(
                    message: message,
                    onRetry: () => context
                        .read<UserDocumentsCubit>()
                        .loadDocuments(widget.userId),
                  ),
                UserDocumentsLoaded(:final documents) =>
                  _documentsBody(documents, isReviewing: false),
                UserDocumentsReviewing(:final documents) =>
                  _documentsBody(documents, isReviewing: true),
              };
            },
          ),
        ],
      ),
    );
  }

  Widget _documentsBody(
    List<VerificationEntity> documents, {
    required bool isReviewing,
  }) {
    if (documents.isEmpty) {
      return const _EmptyState();
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _DriverHeader(user: documents.first.user),
        const SizedBox(height: 20),
        for (final doc in documents) ...[
          _DocumentCard(doc: doc, isReviewing: isReviewing),
          const SizedBox(height: 20),
        ],
      ],
    );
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
          'Review Documents',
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

class _LoadingView extends StatelessWidget {
  const _LoadingView();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Padding(
        padding: EdgeInsets.all(48),
        child: CircularProgressIndicator(color: AppColors.secondary),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.fact_check_outlined, size: 64, color: Color(0xFFD1D5DB)),
          SizedBox(height: 16),
          Text(
            'This user has no verification documents',
            style: TextStyle(fontSize: 16, color: Color(0xFF9CA3AF)),
          ),
        ],
      ),
    );
  }
}

class _DriverHeader extends StatelessWidget {
  const _DriverHeader({required this.user});

  final VerificationUser user;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.accent),
      ),
      child: Wrap(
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
                user.fullName,
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                user.email,
                style:
                    const TextStyle(fontSize: 13, color: AppColors.textSecondary),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _DocumentCard extends StatelessWidget {
  const _DocumentCard({required this.doc, required this.isReviewing});

  final VerificationEntity doc;
  final bool isReviewing;

  @override
  Widget build(BuildContext context) {
    final isMobile = DeviceTypeQuery.isMobile(context);

    return Container(
      padding: EdgeInsets.all(isMobile ? 16 : 24),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.accent),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              DocumentTypeChip(type: doc.documentType),
              VerificationStatusBadge(status: doc.status),
            ],
          ),
          const SizedBox(height: 20),
          _DocumentPreview(url: doc.documentUrl),
          const SizedBox(height: 20),
          _ReviewMeta(doc: doc),
          const SizedBox(height: 24),
          _ActionRow(doc: doc, isReviewing: isReviewing),
        ],
      ),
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

/// One entry per reviewable status, in display order.
typedef _ReviewActionSpec = ({
  VerificationStatus status,
  String label,
  IconData icon,
  bool filled,
});

class _ActionRow extends StatelessWidget {
  const _ActionRow({required this.doc, required this.isReviewing});

  final VerificationEntity doc;
  final bool isReviewing;

  static const List<_ReviewActionSpec> _actions = [
    (
      status: VerificationStatus.underReview,
      label: 'Mark Under Review',
      icon: Icons.visibility_outlined,
      filled: false,
    ),
    (
      status: VerificationStatus.approved,
      label: 'Approve',
      icon: Icons.check_circle_outline,
      filled: true,
    ),
    (
      status: VerificationStatus.rejected,
      label: 'Reject',
      icon: Icons.cancel_outlined,
      filled: false,
    ),
    (
      status: VerificationStatus.resubmit,
      label: 'Request Resubmit',
      icon: Icons.refresh,
      filled: false,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text(
          'Set status',
          style: TextStyle(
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
            for (final action in _actions)
              _ReviewAction(
                label: action.label,
                icon: action.icon,
                color: action.status.color,
                filled: action.filled,
                status: action.status,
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

    return filled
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
          );
  }

  void _submit(BuildContext context) {
    context.read<UserDocumentsCubit>().reviewDocument(doc.id, status);
  }
}

class _ErrorView extends StatelessWidget {
  const _ErrorView({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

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
            label: 'Retry',
            onPressed: onRetry,
            isOutlined: true,
          ),
        ],
      ),
    );
  }
}
