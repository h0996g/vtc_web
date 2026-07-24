import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../../../core/router/route_names.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/widgets/app_button.dart';
import '../../../domain/entities/verification_entity.dart';
import 'document_type_chip.dart';
import 'verification_status_badge.dart';

class DocumentReviewTableMobile extends StatelessWidget {
  const DocumentReviewTableMobile({super.key, required this.documents});

  final List<VerificationEntity> documents;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: documents.map((doc) => _DocumentCard(doc: doc)).toList(),
    );
  }
}

class _DocumentCard extends StatelessWidget {
  const _DocumentCard({required this.doc});

  final VerificationEntity doc;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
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
              Expanded(
                child: Text(
                  doc.user.fullName,
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 15,
                    color: Colors.white,
                  ),
                ),
              ),
              VerificationStatusBadge(status: doc.status),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            doc.user.email,
            style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
          ),
          const SizedBox(height: 12),
          DocumentTypeChip(type: doc.documentType),
          if (doc.reviewedAt != null) ...[
            const SizedBox(height: 10),
            _InfoRow(
              label: 'Reviewed at',
              value: DateFormat('dd MMM yyyy, HH:mm').format(doc.reviewedAt!.toLocal()),
            ),
          ],
          const SizedBox(height: 14),
          AppButton(
            label: 'Review',
            icon: Icons.visibility_outlined,
            width: double.infinity,
            onPressed: () => context.push(RouteNames.documentReviewDetail(doc.id)),
          ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(
          '$label: ',
          style: const TextStyle(fontSize: 13, color: AppColors.textSecondary),
        ),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(fontSize: 13, color: Colors.white),
          ),
        ),
      ],
    );
  }
}
