import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../../core/router/route_names.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/utils/responsive_widget.dart';
import '../../../domain/entities/verification_entity.dart';
import 'document_review_table_mobile_widget.dart';

/// Table of distinct users who have submitted verification documents.
///
/// The API list response carries no per-document data (type, status,
/// reviewed-at) — those live on the per-user screen.
class DocumentReviewTable extends StatelessWidget {
  const DocumentReviewTable({super.key, required this.users});

  final List<VerificationUser> users;

  @override
  Widget build(BuildContext context) {
    return ResponsiveWidget(
      mobile: DocumentReviewTableMobile(users: users),
      desktop: _desktopTable(context),
    );
  }

  Widget _desktopTable(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.accent),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: DataTable(
          headingRowColor: WidgetStateProperty.all(AppColors.accent),
          headingTextStyle: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: AppColors.textSecondary,
          ),
          dataTextStyle: const TextStyle(fontSize: 13, color: Colors.white),
          columnSpacing: 24,
          horizontalMargin: 20,
          columns: const [
            DataColumn(label: Text('DRIVER')),
            DataColumn(label: Text('ACTION')),
          ],
          rows: users.map((user) {
            return DataRow(
              cells: [
                DataCell(
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        user.fullName,
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        user.email,
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                DataCell(
                  TextButton.icon(
                    onPressed: () =>
                        context.push(RouteNames.documentReviewDetail(user.id)),
                    icon: const Icon(Icons.visibility_outlined, size: 18),
                    label: const Text('Review'),
                    style: TextButton.styleFrom(
                      foregroundColor: AppColors.secondary,
                    ),
                  ),
                ),
              ],
            );
          }).toList(),
        ),
      ),
    );
  }
}
