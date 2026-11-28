import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../../core/router/route_names.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/widgets/app_button.dart';
import '../../../domain/entities/verification_entity.dart';

class DocumentReviewTableMobile extends StatelessWidget {
  const DocumentReviewTableMobile({super.key, required this.users});

  final List<VerificationUser> users;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: users.map((user) => _UserCard(user: user)).toList(),
    );
  }
}

class _UserCard extends StatelessWidget {
  const _UserCard({required this.user});

  final VerificationUser user;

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
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  user.fullName,
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 15,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 4),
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
          AppButton(
            label: 'Review',
            icon: Icons.visibility_outlined,
            onPressed: () =>
                context.push(RouteNames.documentReviewDetail(user.id)),
          ),
        ],
      ),
    );
  }
}
