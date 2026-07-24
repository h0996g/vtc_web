import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/device_type.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/shimmer_loader.dart';
import '../cubit/document_review_cubit.dart';
import '../cubit/document_review_state.dart';
import 'widgets/document_review_filter_chips.dart';
import 'widgets/document_review_table_widget.dart';

class DocumentReviewListPage extends StatefulWidget {
  const DocumentReviewListPage({super.key});

  @override
  State<DocumentReviewListPage> createState() => _DocumentReviewListPageState();
}

class _DocumentReviewListPageState extends State<DocumentReviewListPage> {
  @override
  void initState() {
    super.initState();
    context.read<DocumentReviewCubit>().loadDocuments();
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = DeviceTypeQuery.isMobile(context);

    return SingleChildScrollView(
      padding: EdgeInsets.all(isMobile ? 16 : 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _header(),
          const SizedBox(height: 24),
          BlocBuilder<DocumentReviewCubit, DocumentReviewState>(
            builder: (context, state) {
              if (state.isLoading) {
                return const ShimmerTableLoader();
              }
              if (state.isError) {
                return _ErrorView(
                  message: state.error ?? 'Something went wrong',
                  onRetry: () =>
                      context.read<DocumentReviewCubit>().loadDocuments(),
                );
              }
              if (state.isLoaded || state.phase == DocumentReviewPhase.reviewing) {
                if (state.documents.isEmpty) {
                  return const _EmptyState();
                }
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    DocumentReviewFilterChips(
                      selected: state.filter,
                      onSelected: (status) => context
                          .read<DocumentReviewCubit>()
                          .applyFilter(status),
                    ),
                    const SizedBox(height: 20),
                    DocumentReviewTable(documents: state.documents),
                  ],
                );
              }
              return const SizedBox.shrink();
            },
          ),
        ],
      ),
    );
  }

  Widget _header() {
    const title = Text(
      'Document Review',
      style: TextStyle(
        fontSize: 22,
        fontWeight: FontWeight.w700,
        color: Colors.white,
      ),
    );
    const subtitle = Text(
      'Verify driver documents (ID card, license, insurance)',
      style: TextStyle(fontSize: 14, color: Color(0xFF6B7280)),
    );

    if (DeviceTypeQuery.isMobile(context)) {
      return const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [title, SizedBox(height: 4), subtitle],
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: const [title, SizedBox(height: 4), subtitle],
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
            'No documents to review',
            style: TextStyle(fontSize: 16, color: Color(0xFF9CA3AF)),
          ),
        ],
      ),
    );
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
