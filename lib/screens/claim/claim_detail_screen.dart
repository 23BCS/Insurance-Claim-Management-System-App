import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'dart:io' if (dart.library.html) 'dart:html' as html;
import '../../providers/claim_provider.dart';
import '../../models/claim_model.dart';
import '../../utils/app_colors.dart';
import '../../utils/app_text_styles.dart';
import '../../utils/constants.dart';
import 'widgets/claim_info_card.dart';
import 'widgets/status_stepper.dart';
import 'package:universal_io/io.dart';

class ClaimDetailScreen extends StatefulWidget {
  final String claimId;

  const ClaimDetailScreen({Key? key, required this.claimId}) : super(key: key);

  @override
  State<ClaimDetailScreen> createState() => _ClaimDetailScreenState();
}

class _ClaimDetailScreenState extends State<ClaimDetailScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _updateClaimStatus(Claim claim, ClaimStatus newStatus,
      {String? rejectionReason}) {
    final provider = Provider.of<ClaimProvider>(context, listen: false);
    provider.updateClaimStatus(claim.id, newStatus,
        rejectionReason: rejectionReason);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Claim status updated to ${_getStatusString(newStatus)}'),
        backgroundColor: AppColors.success,
      ),
    );
  }

  void _showRejectionDialog(Claim claim) {
    showDialog(
      context: context,
      builder: (context) => _RejectionReasonDialog(
        onReject: (reason) {
          _updateClaimStatus(claim, ClaimStatus.rejected,
              rejectionReason: reason);
        },
      ),
    );
  }

  String _getStatusString(ClaimStatus status) {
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
    return Consumer<ClaimProvider>(
      builder: (context, provider, child) {
        final claim = provider.getClaimById(widget.claimId);

        if (claim == null) {
          return Scaffold(
            appBar: AppBar(
              title: const Text('Claim Details'),
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
            ),
            body: const Center(child: Text('Claim not found')),
          );
        }

        return Scaffold(
          backgroundColor: AppColors.background,
          appBar: AppBar(
            title: Text('Claim #${claim.id}'),
            backgroundColor: AppColors.primary,
            foregroundColor: Colors.white,
            actions: [
              PopupMenuButton(
                icon: const Icon(Icons.more_vert),
                itemBuilder: (context) => [
                  const PopupMenuItem(
                    value: 'edit',
                    child: Row(
                      children: [
                        Icon(Icons.edit, color: Colors.black),
                        SizedBox(width: 8),
                        Text('Edit Claim'),
                      ],
                    ),
                  ),
                  const PopupMenuItem(
                    value: 'delete',
                    child: Row(
                      children: [
                        Icon(Icons.delete, color: Colors.red),
                        SizedBox(width: 8),
                        Text('Delete Claim'),
                      ],
                    ),
                  ),
                ],
                onSelected: (value) {
                  switch (value) {
                    case 'edit':
                      Navigator.of(context)
                          .pushNamed('/create-claim', arguments: claim.id);
                      break;
                    case 'delete':
                      showDialog(
                        context: context,
                        builder: (context) => AlertDialog(
                          title: const Text('Delete Claim'),
                          content: const Text(
                              'Are you sure you want to delete this claim?'),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(context),
                              child: const Text('Cancel'),
                            ),
                            ElevatedButton(
                              onPressed: () {
                                provider.deleteClaim(claim.id);
                                Navigator.pop(context);
                                Navigator.pop(context);
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.error,
                              ),
                              child: const Text('Delete'),
                            ),
                          ],
                        ),
                      );
                      break;
                  }
                },
              ),
            ],
          ),
          body: Column(
            children: [
              ClaimInfoCard(claim: claim),

              // Rejection Reason Display (if rejected)
              if (claim.status == ClaimStatus.rejected &&
                  claim.rejectionReason != null)
                Container(
                  margin: const EdgeInsets.symmetric(horizontal: 16),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.error.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: AppColors.error.withOpacity(0.3),
                      width: 1,
                    ),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.warning_amber_rounded,
                          color: AppColors.error, size: 20),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Rejection Reason:',
                              style: AppTextStyles.bodySmall.copyWith(
                                fontWeight: FontWeight.w600,
                                color: AppColors.error,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              claim.rejectionReason!,
                              style: AppTextStyles.bodyMedium,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

              // Status Action Buttons
              Container(
                padding: const EdgeInsets.all(16),
                color: Colors.white,
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      if (claim.status == ClaimStatus.draft)
                        _buildStatusButton(
                          label: 'Submit',
                          icon: Icons.send,
                          color: const Color.fromARGB(255, 80, 3, 99),
                          onPressed: () => _updateClaimStatus(
                              claim, ClaimStatus.submitted),
                        ),
                      if (claim.status == ClaimStatus.submitted) ...[
                        _buildStatusButton(
                          label: 'Approve',
                          icon: Icons.check_circle,
                          color: const Color.fromARGB(255, 11, 152, 105),
                          onPressed: () =>
                              _updateClaimStatus(claim, ClaimStatus.approved),
                        ),
                        const SizedBox(width: 8),
                        _buildStatusButton(
                          label: 'Reject',
                          icon: Icons.cancel,
                          color: const Color.fromARGB(255, 212, 4, 4),
                          onPressed: () => _showRejectionDialog(claim),
                        ),
                      ],
                      if (claim.status == ClaimStatus.approved) ...[
                        _buildStatusButton(
                          label: 'Settle',
                          icon: Icons.payments,
                          color: AppColors.partiallySettledText,
                          onPressed: () => _updateClaimStatus(
                              claim, ClaimStatus.partiallySettled),
                        ),
                      ],
                    ],
                  ),
                ),
              ),

              StatusStepper(status: claim.status),
              TabBar(
                controller: _tabController,
                labelColor: AppColors.primary,
                unselectedLabelColor: AppColors.textSecondary,
                indicatorColor: AppColors.primary,
                tabs: const [
                  Tab(text: 'Bills'),
                  Tab(text: 'Advances'),
                  Tab(text: 'Settlement'),
                ],
              ),
              Expanded(
                child: TabBarView(
                  controller: _tabController,
                  children: [
                    _buildBillsTab(claim),
                    _buildAdvancesTab(claim),
                    _buildSettlementTab(claim),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildStatusButton({
    required String label,
    required IconData icon,
    required Color color,
    required VoidCallback onPressed,
  }) {
    return ElevatedButton.icon(
      onPressed: onPressed,
      icon: Icon(icon, size: 18),
      label: Text(label),
      style: ElevatedButton.styleFrom(
        backgroundColor: color,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
    );
  }

  Widget _buildBillsTab(Claim claim) {
    if (claim.bills.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.receipt_long,
                size: 64, color: AppColors.greyLight),
            const SizedBox(height: 16),
            Text(
              'No bills added',
              style: AppTextStyles.h4.copyWith(color: AppColors.textSecondary),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(AppConstants.paddingMedium),
      itemCount: claim.bills.length,
      itemBuilder: (context, index) {
        final bill = claim.bills[index];
        return Container(
          margin: const EdgeInsets.only(bottom: AppConstants.paddingMedium),
          padding: const EdgeInsets.all(AppConstants.paddingMedium),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(AppConstants.radiusMedium),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Show bill image if available
              if (bill.imagePath != null)
                GestureDetector(
                  onTap: () {
                    // Show full image in dialog
                    showDialog(
                      context: context,
                      builder: (context) => Dialog(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            AppBar(
                              title: Text(bill.name),
                              leading: IconButton(
                                icon: const Icon(Icons.close),
                                onPressed: () => Navigator.pop(context),
                              ),
                            ),
                            Expanded(
                              child: InteractiveViewer(
                                child: kIsWeb
                                    ? Image.network(
                                        bill.imagePath!,
                                        fit: BoxFit.contain,
                                        errorBuilder: (context, error, stackTrace) {
                                          return const Padding(
                                            padding: EdgeInsets.all(20.0),
                                            child: Text('Image not available'),
                                          );
                                        },
                                      )
                                    : Image.file(
                                        File(bill.imagePath!),
                                        fit: BoxFit.contain,
                                        errorBuilder: (context, error, stackTrace) {
                                          return const Padding(
                                            padding: EdgeInsets.all(20.0),
                                            child: Text('Image not available'),
                                          );
                                        },
                                      ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                  child: Container(
                    constraints: const BoxConstraints(
                      maxHeight: 200,
                      minHeight: 150,
                    ),
                    width: double.infinity,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: kIsWeb
                          ? Image.network(
                              bill.imagePath!,
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) {
                                return Container(
                                  height: 150,
                                  color: AppColors.greyLight.withOpacity(0.2),
                                  child: const Center(
                                    child: Icon(Icons.broken_image,
                                        size: 40, color: AppColors.greyLight),
                                  ),
                                );
                              },
                            )
                          : Image.file(
                              File(bill.imagePath!),
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) {
                                return Container(
                                  height: 150,
                                  color: AppColors.greyLight.withOpacity(0.2),
                                  child: const Center(
                                    child: Icon(Icons.broken_image,
                                        size: 40, color: AppColors.greyLight),
                                  ),
                                );
                              },
                            ),
                    ),
                  ),
                ),
              if (bill.imagePath != null) const SizedBox(height: 12),

              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(child: Text(bill.name, style: AppTextStyles.h4)),
                  Text(
                    '\$${bill.amount.toStringAsFixed(0)}',
                    style: AppTextStyles.amountMedium
                        .copyWith(color: AppColors.primary),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  const Icon(Icons.calendar_today,
                      size: 16, color: AppColors.textSecondary),
                  const SizedBox(width: 4),
                  Text(
                    'Bill Date: ${DateFormat('MM/dd/yyyy').format(bill.billDate)}',
                    style: AppTextStyles.bodySmall,
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Row(
                children: [
                  const Icon(Icons.event,
                      size: 16, color: AppColors.textSecondary),
                  const SizedBox(width: 4),
                  Text(
                    'Due Date: ${DateFormat('MM/dd/yyyy').format(bill.dueDate)}',
                    style: AppTextStyles.bodySmall,
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: bill.isPaid
                          ? AppColors.approved
                          : AppColors.rejected.withOpacity(0.8),
                      borderRadius:
                          BorderRadius.circular(AppConstants.radiusSmall),
                    ),
                    child: Text(
                      bill.isPaid ? 'Paid' : 'Unpaid',
                      style: AppTextStyles.bodySmall.copyWith(
                        color: AppColors.white,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  if (bill.imagePath != null) ...[
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: AppColors.success.withOpacity(0.1),
                        borderRadius:
                            BorderRadius.circular(AppConstants.radiusSmall),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.image,
                              size: 14, color: AppColors.success),
                          const SizedBox(width: 4),
                          Text(
                            'Image',
                            style: AppTextStyles.bodySmall.copyWith(
                              color: AppColors.success,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildAdvancesTab(Claim claim) {
    if (claim.advances.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.payments, size: 64, color: AppColors.greyLight),
            const SizedBox(height: 16),
            Text(
              'No advances recorded',
              style: AppTextStyles.h4.copyWith(color: AppColors.textSecondary),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(AppConstants.paddingMedium),
      itemCount: claim.advances.length,
      itemBuilder: (context, index) {
        final advance = claim.advances[index];
        return Container(
          margin: const EdgeInsets.only(bottom: AppConstants.paddingMedium),
          padding: const EdgeInsets.all(AppConstants.paddingMedium),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(AppConstants.radiusMedium),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.approved.withOpacity(0.6),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.payments, color: AppColors.approvedText),
              ),
              const SizedBox(width: AppConstants.paddingMedium),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(advance.name, style: AppTextStyles.h4),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        const Icon(Icons.calendar_today,
                            size: 16, color: AppColors.textSecondary),
                        const SizedBox(width: 4),
                        Text(
                          DateFormat('MM/dd/yyyy').format(advance.date),
                          style: AppTextStyles.bodySmall,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Text(
                '\$${advance.amount.toStringAsFixed(0)}',
                style: AppTextStyles.amountMedium
                    .copyWith(color: const Color.fromARGB(255, 17, 17, 17)),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildSettlementTab(Claim claim) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppConstants.paddingMedium),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(AppConstants.paddingMedium),
            decoration: BoxDecoration(
              color: AppColors.primary.withOpacity(0.1),
              borderRadius: BorderRadius.circular(AppConstants.radiusMedium),
            ),
            child: Column(
              children: [
                _buildSummaryRow(
                    'Total Bills:', claim.totalBills, AppColors.textPrimary),
                const Divider(),
                _buildSummaryRow('Total Advances:', claim.totalAdvances,
                    AppColors.approvedText),
                const Divider(),
                _buildSummaryRow('Total Settled:', claim.totalSettlements,
                    AppColors.success),
                const Divider(),
                _buildSummaryRow(
                    'Pending Amount:', claim.pendingAmount, AppColors.primary,
                    isBold: true, isLarge: true),
              ],
            ),
          ),
          const SizedBox(height: AppConstants.paddingLarge),
          Text('Settlement History', style: AppTextStyles.h4),
          const SizedBox(height: AppConstants.paddingMedium),
          if (claim.settlements.isEmpty)
            Center(
              child: Padding(
                padding: const EdgeInsets.all(AppConstants.paddingLarge),
                child: Column(
                  children: [
                    const Icon(Icons.history,
                        size: 64, color: AppColors.greyLight),
                    const SizedBox(height: 16),
                    Text(
                      'No settlements yet',
                      style: AppTextStyles.h4
                          .copyWith(color: AppColors.textSecondary),
                    ),
                  ],
                ),
              ),
            )
          else
            ...claim.settlements.map(
              (settlement) => Container(
                margin:
                    const EdgeInsets.only(bottom: AppConstants.paddingMedium),
                padding: const EdgeInsets.all(AppConstants.paddingMedium),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius:
                      BorderRadius.circular(AppConstants.radiusMedium),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Settlement #${settlement.id}',
                            style: AppTextStyles.h4),
                        Text(
                          '\$${settlement.amount.toStringAsFixed(0)}',
                          style: AppTextStyles.amountMedium
                              .copyWith(color: AppColors.success),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(settlement.description, style: AppTextStyles.bodyMedium),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        const Icon(Icons.calendar_today,
                            size: 16, color: AppColors.textSecondary),
                        const SizedBox(width: 4),
                        Text(
                          DateFormat('MM/dd/yyyy').format(settlement.date),
                          style: AppTextStyles.bodySmall,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildSummaryRow(String label, double amount, Color color,
      {bool isBold = false, bool isLarge = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style:
                (isLarge ? AppTextStyles.h4 : AppTextStyles.bodyMedium).copyWith(
              fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
            ),
          ),
          Text(
            '\$${amount.toStringAsFixed(0)}',
            style: (isLarge
                    ? AppTextStyles.amountLarge
                    : AppTextStyles.amountMedium)
                .copyWith(
              color: color,
              fontWeight: isBold ? FontWeight.bold : FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

// Rejection Reason Dialog
class _RejectionReasonDialog extends StatefulWidget {
  final Function(String) onReject;

  const _RejectionReasonDialog({required this.onReject});

  @override
  State<_RejectionReasonDialog> createState() => _RejectionReasonDialogState();
}

class _RejectionReasonDialogState extends State<_RejectionReasonDialog> {
  String? _selectedReason;
  final _customReasonController = TextEditingController();

  final List<String> _predefinedReasons = [
    'Incomplete documentation',
    'Bill amount exceeds policy limit',
    'Treatment not covered under policy',
    'Duplicate claim submission',
    'Invalid hospital/clinic',
    'Other',
  ];

  @override
  void dispose() {
    _customReasonController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Row(
        children: [
          const Icon(Icons.cancel, color: AppColors.error),
          const SizedBox(width: 8),
          const Text('Reject Claim'),
        ],
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Please select a reason for rejection:',
              style: AppTextStyles.bodyMedium.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 16),
            ..._predefinedReasons.map((reason) => RadioListTile<String>(
                  title: Text(reason, style: AppTextStyles.bodyMedium),
                  value: reason,
                  groupValue: _selectedReason,
                  activeColor: AppColors.primary,
                  contentPadding: EdgeInsets.zero,
                  onChanged: (value) {
                    setState(() {
                      _selectedReason = value;
                    });
                  },
                )),
            if (_selectedReason == 'Other') ...[
              const SizedBox(height: 8),
              TextField(
                controller: _customReasonController,
                decoration: const InputDecoration(
                  labelText: 'Specify reason',
                  hintText: 'Enter custom rejection reason...',
                  border: OutlineInputBorder(),
                ),
                maxLines: 3,
              ),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: () {
            if (_selectedReason == null) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                    content: Text('Please select a rejection reason')),
              );
              return;
            }

            if (_selectedReason == 'Other' &&
                _customReasonController.text.trim().isEmpty) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                    content: Text('Please specify a custom reason')),
              );
              return;
            }

            final reason = _selectedReason == 'Other'
                ? _customReasonController.text.trim()
                : _selectedReason!;

            widget.onReject(reason);
            Navigator.pop(context);
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.error,
            foregroundColor: Colors.white,
          ),
          child: const Text('Reject Claim'),
        ),
      ],
    );
  }
}