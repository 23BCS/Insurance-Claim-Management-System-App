import 'package:flutter/material.dart';
import '../models/claim_model.dart';
import '../utils/app_colors.dart';
import '../utils/app_text_styles.dart';
import '../utils/constants.dart';

class StatusBadge extends StatelessWidget {
  final ClaimStatus status; 
  final bool isLarge;

  const StatusBadge({
    Key? key,
    required this.status,
    this.isLarge = false,
  }) : super(key: key);

  Color _getBackgroundColor() {
    switch (status) {
      case ClaimStatus.draft:
        return AppColors.draft;
      case ClaimStatus.submitted:
        return AppColors.submitted;
      case ClaimStatus.approved:
        return AppColors.approved;
      case ClaimStatus.rejected:
        return AppColors.rejected;
      case ClaimStatus.partiallySettled:
        return AppColors.partiallySettled;
    }
  }

  Color _getTextColor() {
    switch (status) {
      case ClaimStatus.draft:
        return AppColors.draftText;
      case ClaimStatus.submitted:
        return AppColors.submittedText;
      case ClaimStatus.approved:
        return AppColors.approvedText;
      case ClaimStatus.rejected:
        return AppColors.rejectedText;
      case ClaimStatus.partiallySettled:
        return AppColors.partiallySettledText;
    }
  }

  String _getStatusText() {
    switch (status) {
      case ClaimStatus.draft:
        return 'Draft';
      case ClaimStatus.submitted:
        return 'Submitted';
      case ClaimStatus.approved:
        return 'Approved';
      case ClaimStatus.rejected:
        return 'Rejected';
      case ClaimStatus.partiallySettled:
        return 'Partially Settled';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: isLarge ? 16 : 12,
        vertical: isLarge ? 8 : 6,
      ),
      decoration: BoxDecoration(
        color: _getBackgroundColor(),
        borderRadius: BorderRadius.circular(
          isLarge ? AppConstants.radiusMedium : AppConstants.radiusSmall,
        ),
      ),
      child: Text(
        _getStatusText(),
        style: (isLarge ? AppTextStyles.bodyMedium : AppTextStyles.bodySmall)
            .copyWith(
          color: _getTextColor(),
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}