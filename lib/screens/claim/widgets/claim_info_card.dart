import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../models/claim_model.dart';
import '../../../utils/app_colors.dart';
import '../../../utils/app_text_styles.dart';
import '../../../utils/constants.dart';
import '../../../widgets/status_badge.dart';

class ClaimInfoCard extends StatelessWidget {
  final Claim claim;

  const ClaimInfoCard({Key? key, required this.claim}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.all(AppConstants.paddingMedium),
      padding: const EdgeInsets.all(AppConstants.paddingMedium),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppConstants.radiusMedium),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      claim.patientName,
                      style: AppTextStyles.h3,
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        const Icon(
                          Icons.location_on,
                          size: 16,
                          color: AppColors.primary,
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            claim.hospitalName,
                            style: AppTextStyles.bodyMedium.copyWith(
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        const Icon(
                          Icons.calendar_today,
                          size: 16,
                          color: AppColors.textSecondary,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          DateFormat('MM/dd/yyyy').format(claim.claimDate),
                          style: AppTextStyles.bodySmall,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    'Total',
                    style: AppTextStyles.bodySmall,
                  ),
                  Text(
                    '\$${claim.totalAmount.toStringAsFixed(0)}',
                    style: AppTextStyles.amountLarge.copyWith(
                      color: AppColors.primary,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: AppConstants.paddingMedium),
          const Divider(),
          const SizedBox(height: AppConstants.paddingSmall),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildInfoChip('Bills', claim.totalBills, AppColors.draft),
              _buildInfoChip('Advance', claim.totalAdvances, AppColors.approved),
              _buildInfoChip('Pending', claim.pendingAmount, AppColors.rejected),
            ],
          ),
          const SizedBox(height: AppConstants.paddingMedium),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Status:',
                style: AppTextStyles.bodyMedium,
              ),
              StatusBadge(status: claim.status, isLarge: true),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildInfoChip(String label, double amount, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 12,
        vertical: 8,
      ),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(AppConstants.radiusSmall),
      ),
      child: Column(
        children: [
          Text(
            label,
            style: AppTextStyles.bodySmall,
          ),
          Text(
            '\$${amount.toStringAsFixed(0)}',
            style: AppTextStyles.amountSmall.copyWith(
              color: color == AppColors.draft
                  ? AppColors.draftText
                  : color == AppColors.approved
                      ? AppColors.approvedText
                      : AppColors.rejectedText,
            ),
          ),
        ],
      ),
    );
  }
}