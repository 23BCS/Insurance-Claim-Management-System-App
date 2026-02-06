import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/claim_provider.dart';
import '../models/claim_model.dart';
import '../utils/app_colors.dart';
import '../utils/app_text_styles.dart';
import '../utils/constants.dart';
import '../widgets/summary_card.dart';
import '../widgets/status_badge.dart';
import '../widgets/empty_card.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({Key? key}) : super(key: key);

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  String _selectedFilter = 'All Claims';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(AppConstants.paddingMedium),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildWelcomeSection(),
                    const SizedBox(height: AppConstants.paddingMedium),
                    _buildSummaryCards(),
                    const SizedBox(height: AppConstants.paddingMedium),
                    _buildPendingAmount(),
                    const SizedBox(height: AppConstants.paddingMedium),
                    _buildFilterTabs(),
                    const SizedBox(height: AppConstants.paddingMedium),
                    _buildClaimsList(),
                    const SizedBox(height: AppConstants.paddingLarge),
                    _buildStatusLegend(),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.of(context).pushNamed('/create-claim');
        },
        backgroundColor: AppColors.primary,
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text(
          'New Claim',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
        ),
      ),
      bottomNavigationBar: _buildBottomNavigationBar(),
    );
  }

  Widget _buildHeader() {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [AppColors.primary, AppColors.primaryDark],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      padding: const EdgeInsets.all(AppConstants.paddingMedium),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            AppConstants.appName,
            style: AppTextStyles.h3.copyWith(color: Colors.white),
          ),
          Stack(
            children: [
              IconButton(
                onPressed: () {
                  _showNotificationDialog(context);
                },
                icon: const Icon(Icons.notifications, color: Colors.white),
              ),
              Positioned(
                right: 8,
                top: 8,
                child: Container(
                  padding: const EdgeInsets.all(4),
                  decoration: const BoxDecoration(
                    color: Color.fromARGB(255, 181, 5, 16),
                    shape: BoxShape.circle,
                  ),
                  child: const Text(
                    '2',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildWelcomeSection() {
    return Container(
      padding: const EdgeInsets.all(AppConstants.paddingMedium),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppConstants.radiusMedium),
      ),
      child: Row(
        children: [
          const CircleAvatar(
            radius: 24,
            backgroundColor: AppColors.primary,
            child: Icon(Icons.person, color: Colors.white, size: 28),
          ),
          const SizedBox(width: AppConstants.paddingMedium),
          Text('Welcome, ANAND!', style: AppTextStyles.h4),
        ],
      ),
    );
  }

  // Consumer pattern - These update automatically when provider changes
  Widget _buildSummaryCards() {
    return Consumer<ClaimProvider>(
      builder: (context, provider, child) {
        return Row(
          children: [
            Expanded(
              child: SummaryCard(
                count: provider.getCountByStatus(ClaimStatus.draft).toString(),
                label: 'Draft',
                backgroundColor: AppColors.draft,
                textColor: AppColors.white,
              ),
            ),
            const SizedBox(width: AppConstants.paddingMedium),
            Expanded(
              child: SummaryCard(
                count: provider
                    .getCountByStatus(ClaimStatus.submitted)
                    .toString(),
                label: 'Submitted',
                backgroundColor: AppColors.submitted,
                textColor: AppColors.white,
              ),
            ),
            const SizedBox(width: AppConstants.paddingMedium),
            Expanded(
              child: SummaryCard(
                count: provider
                    .getCountByStatus(ClaimStatus.approved)
                    .toString(),
                label: 'Approved',
                backgroundColor: AppColors.approved,
                textColor: AppColors.white,
              ),
            ),
            const SizedBox(width: AppConstants.paddingMedium),
            Expanded(
              child: SummaryCard(
                count: provider
                    .getCountByStatus(ClaimStatus.rejected)
                    .toString(),
                label: 'Rejected',
                backgroundColor: const Color.fromARGB(255, 218, 12, 30),
                textColor: AppColors.white,
              ),
            ),
          ],
        );
      },
    );
  }

  // Pending amount updates automatically
  Widget _buildPendingAmount() {
    return Consumer<ClaimProvider>(
      builder: (context, provider, child) {
        return Container(
          padding: const EdgeInsets.all(AppConstants.paddingMedium),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(AppConstants.radiusMedium),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Pending Amount:', style: AppTextStyles.bodyMedium),
                  const SizedBox(height: 4),
                  Text(
                    '\$${provider.totalPendingAmount.toStringAsFixed(0)}',
                    style: AppTextStyles.amountLarge.copyWith(
                      color: AppColors.primary,
                    ),
                  ),
                ],
              ),
              const Icon(
                Icons.arrow_forward_ios,
                color: AppColors.textSecondary,
                size: 20,
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildFilterTabs() {
    final tabs = ['Pending', 'Approved', 'All Claims'];

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          ElevatedButton.icon(
            onPressed: () {
              Navigator.of(context).pushNamed('/create-claim');
            },
            icon: const Icon(Icons.add, size: 18),
            label: const Text('New Claim'),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppConstants.radiusSmall),
              ),
              padding: const EdgeInsets.symmetric(
                horizontal: AppConstants.paddingMedium,
                vertical: 10,
              ),
            ),
          ),
          const SizedBox(width: AppConstants.paddingSmall),
          ...tabs.map(
            (tab) => Padding(
              padding: const EdgeInsets.only(right: AppConstants.paddingSmall),
              child: FilterChip(
                label: Text(tab),
                selected: _selectedFilter == tab,
                onSelected: (selected) {
                  setState(() {
                    _selectedFilter = tab;
                  });
                },
                backgroundColor: Colors.white,
                selectedColor: AppColors.primary.withOpacity(0.2),
                labelStyle: AppTextStyles.bodyMedium.copyWith(
                  color: _selectedFilter == tab
                      ? AppColors.primary
                      : AppColors.textSecondary,
                  fontWeight: _selectedFilter == tab
                      ? FontWeight.w600
                      : FontWeight.normal,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppConstants.radiusSmall),
                  side: BorderSide(
                    color: _selectedFilter == tab
                        ? AppColors.primary
                        : AppColors.greyLight,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildClaimsList() {
    return Consumer<ClaimProvider>(
      builder: (context, provider, child) {
        List<Claim> filteredClaims;

        switch (_selectedFilter) {
          case 'Pending':
            filteredClaims = provider.pendingClaims;
            break;
          case 'Approved':
            filteredClaims = provider.approvedClaims;
            break;
          default:
            filteredClaims = provider.claims;
        }

        if (filteredClaims.isEmpty) {
          return EmptyStateWidget(
            icon: Icons.assignment_outlined,
            title: 'No Claims Found',
            message: 'Start by creating your first insurance claim',
            buttonText: 'Create New Claim',
            onButtonPressed: () {
              Navigator.of(context).pushNamed('/create-claim');
            },
          );
        }

        return Column(
          children: filteredClaims
              .map((claim) => _buildClaimCard(claim))
              .toList(),
        );
      },
    );
  }

  Widget _buildClaimCard(Claim claim) {
    IconData hospitalIcon;
    Color iconColor;
   
    switch (claim.status) {
      case ClaimStatus.approved:
        hospitalIcon = Icons.check_circle;
        iconColor = AppColors.approvedText;
        break;
      case ClaimStatus.rejected:
        hospitalIcon = Icons.cancel;
        iconColor = AppColors.rejectedText;
        break;
      default:
        hospitalIcon = Icons.local_hospital;
        iconColor = AppColors.primary;
    }

    return Container(
      margin: const EdgeInsets.only(bottom: AppConstants.paddingMedium),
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
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: iconColor.withOpacity(0.3),
                  shape: BoxShape.circle,
                ),
                child: Icon(hospitalIcon, color: iconColor, size: 24),
              ),
              const SizedBox(width: AppConstants.paddingMedium),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Claim #${claim.id}', style: AppTextStyles.h4),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        const Icon(
                          Icons.location_on,
                          size: 16,
                          color: AppColors.primary,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          claim.hospitalName,
                          style: AppTextStyles.bodyMedium.copyWith(
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  PopupMenuButton(
                    icon: const Icon(Icons.more_vert),
                    itemBuilder: (context) => [
                      const PopupMenuItem(
                        value: 'view',
                        child: Text('View Details'),
                      ),
                      const PopupMenuItem(
                        value: 'edit',
                        child: Text('Edit Claim'),
                      ),
                      const PopupMenuItem(
                        value: 'delete',
                        child: Text('Delete'),
                      ),
                    ],
                    onSelected: (value) {
                      if (value == 'view') {
                        Navigator.of(
                          context,
                        ).pushNamed('/claim-detail', arguments: claim.id);
                      } else if (value == 'edit') {
                        Navigator.of(
                          context,
                        ).pushNamed('/create-claim', arguments: claim.id);
                      } else if (value == 'delete') {
                        _showDeleteDialog(claim);
                      }
                    },
                  ),
                  Text(
                    'Total: \$${claim.totalAmount.toStringAsFixed(0)}',
                    style: AppTextStyles.amountMedium,
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: AppConstants.paddingMedium),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildAmountChip('Bills', claim.totalBills, AppColors.draft),
              _buildAmountChip(
                'Advance',
                claim.totalAdvances,
                AppColors.approved,
              ),
              _buildAmountChip(
                'Pending',
                claim.pendingAmount,
                AppColors.rejected,
              ),
            ],
          ),
          const SizedBox(height: AppConstants.paddingMedium),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Text('Status: ', style: AppTextStyles.bodyMedium),
                  StatusBadge(status: claim.status),
                ],
              ),
              Row(
                children: [
                  ElevatedButton(
                    onPressed: () {
                      Navigator.of(
                        context,
                      ).pushNamed('/claim-detail', arguments: claim.id);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(
                          AppConstants.radiusSmall,
                        ),
                      ),
                    ),
                    child: const Text('View Details'),
                  ),
                  if (claim.status == ClaimStatus.draft) ...[
                    const SizedBox(width: 8),
                    ElevatedButton(
                      onPressed: () {
                        Navigator.of(
                          context,
                        ).pushNamed('/create-claim', arguments: claim.id);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 8,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(
                            AppConstants.radiusSmall,
                          ),
                        ),
                      ),
                      child: const Text('Edit Claim'),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _showDeleteDialog(Claim claim) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Claim'),
        content: Text(
          'Are you sure you want to delete Claim #${claim.id}?\n\nThis action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              final provider = Provider.of<ClaimProvider>(
                context,
                listen: false,
              );
              provider.deleteClaim(claim.id);
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Claim #${claim.id} deleted successfully'),
                  backgroundColor: AppColors.success,
                  duration: const Duration(seconds: 2),
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.error,
              foregroundColor: Colors.white,
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  Widget _buildAmountChip(String label, double amount, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(AppConstants.radiusSmall),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: AppTextStyles.bodySmall),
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

  Widget _buildStatusLegend() {
    return Container(
      padding: const EdgeInsets.all(AppConstants.paddingMedium),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppConstants.radiusMedium),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _buildLegendItem(
            Icons.description,
            'Draft',
            const Color.fromARGB(255, 42, 50, 160),
            '2',
          ),
          _buildLegendItem(
            Icons.send,
            'Submitted',
            const Color.fromARGB(255, 80, 3, 99),
            '1',
          ),
          _buildLegendItem(
            Icons.check_circle,
            'Approved',
            const Color.fromARGB(255, 7, 109, 75),
            '3',
          ),
          _buildLegendItem(
            Icons.cancel,
            'Rejected',
            const Color.fromARGB(255, 147, 5, 5),
            '1',
          ),
          _buildLegendItem(
            Icons.payments,
            'Partially Settled',
            AppColors.partiallySettledText.withOpacity(0.7),
            '0',
          ),
        ],
      ),
    );
  }

  Widget _buildLegendItem(
    IconData icon,
    String label,
    Color color,
    String count,
  ) {
    return Column(
      children: [
        Stack(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: color, size: 20),
            ),
            if (count != '0')
              Positioned(
                right: 0,
                top: 0,
                child: Container(
                  padding: const EdgeInsets.all(4),
                  decoration: const BoxDecoration(
                    color: AppColors.error,
                    shape: BoxShape.circle,
                  ),
                  constraints: const BoxConstraints(
                    minWidth: 16,
                    minHeight: 16,
                  ),
                  child: Center(
                    child: Text(
                      count,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: AppTextStyles.bodySmall,
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Widget _buildBottomNavigationBar() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        backgroundColor: Colors.white,
        selectedItemColor: AppColors.primary,
        unselectedItemColor: AppColors.textSecondary,
        currentIndex: 0,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.dashboard),
            label: 'Dashboard',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.receipt_long),
            label: 'Bills',
          ),
          BottomNavigationBarItem(icon: Icon(Icons.payment), label: 'Advances'),
          BottomNavigationBarItem(
            icon: Icon(Icons.payments),
            label: 'Settlements',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.settings),
            label: 'Settings',
          ),
        ],
        onTap: (index) {
          switch (index) {
            case 0:
              // Already on dashboard
              break;
            case 1:
              Navigator.of(context).pushNamed('/bills');
              break;
            case 2:
              Navigator.of(context).pushNamed('/advances');
              break;
            case 3:
              Navigator.of(context).pushNamed('/settlements');
              break;
            case 4:
              Navigator.of(context).pushNamed('/settings');
              break;
          }
        },
      ),
    );
  }

  void _showNotificationDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            const Icon(Icons.notifications, color: AppColors.primary),
            const SizedBox(width: 8),
            const Text('Notifications'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildNotificationItem(
              'Claim #1234 Approved',
              'Your claim has been approved for \$500',
              Icons.check_circle,
              AppColors.success,
            ),
            const Divider(),
            _buildNotificationItem(
              'Payment Processed',
              'Advance payment of \$200 has been processed',
              Icons.payment,
              AppColors.primary,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  Widget _buildNotificationItem(
    String title,
    String message,
    IconData icon,
    Color color,
  ) {
    return ListTile(
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          shape: BoxShape.circle,
        ),
        child: Icon(icon, color: color, size: 20),
      ),
      title: Text(
        title,
        style: AppTextStyles.bodyMedium.copyWith(fontWeight: FontWeight.w600),
      ),
      subtitle: Text(message, style: AppTextStyles.bodySmall),
    );
  }
}
