import 'package:flutter/material.dart';
import '../../../models/claim_model.dart';
import '../../../utils/app_colors.dart';
import '../../../utils/app_text_styles.dart';
import '../../../utils/constants.dart';

class StatusStepper extends StatelessWidget {
  final ClaimStatus status;

  const StatusStepper({Key? key, required this.status}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(
        horizontal: AppConstants.paddingMedium,
        vertical: AppConstants.paddingSmall,
      ),
      padding: const EdgeInsets.all(AppConstants.paddingMedium),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppConstants.radiusMedium),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _buildStep(Icons.description, 'Draft', ClaimStatus.draft, 0),
          _buildConnector(0),
          _buildStep(Icons.send, 'Submitted', ClaimStatus.submitted, 1),
          _buildConnector(1),
          _buildStep(Icons.check_circle, 'Approved', ClaimStatus.approved, 2),
          _buildConnector(2),
          _buildStep(Icons.cancel, 'Rejected', ClaimStatus.rejected, 3),
          _buildConnector(3),
          _buildStep(Icons.payments, 'Settled', ClaimStatus.partiallySettled, 4),
        ],
      ),
    );
  }

  Widget _buildStep(
      IconData icon, String label, ClaimStatus stepStatus, int index) {
    final isActive = status == stepStatus;
    final isPassed = _isStepPassed(stepStatus);

    Color iconColor;
    Color backgroundColor;

    if (isActive) {
      iconColor = _getStatusColor(status);
      backgroundColor = _getStatusColor(status).withOpacity(0.2);
    } else if (isPassed) {
      iconColor = AppColors.success;
      backgroundColor = AppColors.success.withOpacity(0.2);
    } else {
      iconColor = AppColors.greyLight;
      backgroundColor = AppColors.greyLight.withOpacity(0.2);
    }

    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: backgroundColor,
            shape: BoxShape.circle,
          ),
          child: Icon(
            icon,
            color: iconColor,
            size: 20,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: AppTextStyles.bodySmall.copyWith(
            color: isActive ? _getStatusColor(status) : AppColors.textSecondary,
            fontWeight: isActive ? FontWeight.w600 : FontWeight.normal,
          ),
          textAlign: TextAlign.center,
        ),
        if (isActive)
          Container(
            margin: const EdgeInsets.only(top: 4),
            width: 20,
            height: 3,
            decoration: BoxDecoration(
              color: _getStatusColor(status),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
      ],
    );
  }

  Widget _buildConnector(int index) {
    final isPassed = _isConnectorPassed(index);

    return Expanded(
      child: Container(
        height: 2,
        color: isPassed ? AppColors.success : AppColors.greyLight,
      ),
    );
  }

  bool _isStepPassed(ClaimStatus stepStatus) {
    final statusOrder = [
      ClaimStatus.draft,
      ClaimStatus.submitted,
      ClaimStatus.approved,
      ClaimStatus.partiallySettled,
    ];

    final currentIndex = statusOrder.indexOf(status);
    final stepIndex = statusOrder.indexOf(stepStatus);

    if (currentIndex == -1 || stepIndex == -1) return false;

    return stepIndex < currentIndex;
  }

  bool _isConnectorPassed(int connectorIndex) {
    final statusOrder = [
      ClaimStatus.draft,
      ClaimStatus.submitted,
      ClaimStatus.approved,
      ClaimStatus.rejected,
      ClaimStatus.partiallySettled,
    ];

    final currentIndex = statusOrder.indexOf(status);

    if (currentIndex == -1) return false;

    return connectorIndex < currentIndex;
  }

  Color _getStatusColor(ClaimStatus status) {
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
}