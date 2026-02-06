import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../providers/claim_provider.dart';
import '../../models/claim_model.dart';
import '../../utils/app_colors.dart';
import '../../utils/app_text_styles.dart';
import '../../utils/constants.dart';
import '../../widgets/empty_card.dart';

class BillsScreen extends StatefulWidget {
  const BillsScreen({Key? key}) : super(key: key);

  @override
  State<BillsScreen> createState() => _BillsScreenState();
}

class _BillsScreenState extends State<BillsScreen> {
  String _selectedFilter = 'Unpaid';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Bills'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          _buildHeader(),
          const SizedBox(height: 8),
          _buildFilterChips(),
          const SizedBox(height: 8),
          Expanded(child: _buildBillsList()),
        ],
      ),
      bottomNavigationBar: _buildBottomNavigationBar(context),
    );
  }

  Widget _buildHeader() {
    return Consumer<ClaimProvider>(
      builder: (context, provider, child) {
        double totalPending = 0;
        for (var claim in provider.claims) {
          for (var bill in claim.bills) {
            if (!bill.isPaid) {
              totalPending += bill.amount;
            }
          }
        }

        return Container(
          margin: const EdgeInsets.all(AppConstants.paddingMedium),
          padding: const EdgeInsets.all(AppConstants.paddingMedium),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [AppColors.primary, AppColors.primaryDark],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(AppConstants.radiusMedium),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Total Pending Amount:',
                    style: AppTextStyles.bodyMedium.copyWith(
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '\$${totalPending.toStringAsFixed(0)}',
                    style: AppTextStyles.h2.copyWith(color: Colors.white),
                  ),
                ],
              ),
              const Icon(Icons.arrow_forward_ios, color: Colors.white),
            ],
          ),
        );
      },
    );
  }

  Widget _buildFilterChips() {
    final filters = ['All', 'Draft', 'Unpaid', 'Paid'];

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(
        horizontal: AppConstants.paddingMedium,
      ),
      child: Row(
        children: filters.map((filter) {
          return Padding(
            padding: const EdgeInsets.only(right: AppConstants.paddingSmall),
            child: FilterChip(
              label: Text(filter),
              selected: _selectedFilter == filter,
              onSelected: (selected) {
                setState(() {
                  _selectedFilter = filter;
                });
              },
              backgroundColor: Colors.white,
              selectedColor: AppColors.primary.withOpacity(0.2),
              labelStyle: AppTextStyles.bodyMedium.copyWith(
                color: _selectedFilter == filter
                    ? AppColors.primary
                    : AppColors.textSecondary,
                fontWeight: _selectedFilter == filter
                    ? FontWeight.w600
                    : FontWeight.normal,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppConstants.radiusSmall),
                side: BorderSide(
                  color: _selectedFilter == filter
                      ? AppColors.primary
                      : AppColors.greyLight,
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildBillsList() {
    return Consumer<ClaimProvider>(
      builder: (context, provider, child) {
        final allBills = <Map<String, dynamic>>[];

        for (var claim in provider.claims) {
          for (var bill in claim.bills) {
            allBills.add({'claim': claim, 'bill': bill});
          }
        }

        final filteredBills = allBills.where((item) {
          final bill = item['bill'];
          final claim = item['claim'];
          switch (_selectedFilter) {
            case 'Draft':
              return claim.status == ClaimStatus.draft;
            case 'Unpaid':
              return !bill.isPaid;
            case 'Paid':
              return bill.isPaid;
            default:
              return true;
          }
        }).toList();

        if (filteredBills.isEmpty) {
          return const EmptyStateWidget(
            icon: Icons.receipt_long,
            title: 'No Bills Found',
            message: 'There are no bills matching your filter',
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(AppConstants.paddingMedium),
          itemCount: filteredBills.length,
          itemBuilder: (context, index) {
            final item = filteredBills[index];
            final claim = item['claim'];
            final bill = item['bill'];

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
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(bill.name, style: AppTextStyles.h4),
                            const SizedBox(height: 4),
                            Text(
                              'Claim #${claim.id}',
                              style: AppTextStyles.bodySmall.copyWith(
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            '\$${bill.amount.toStringAsFixed(0)}',
                            style: AppTextStyles.amountMedium.copyWith(
                              color: AppColors.primary,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: bill.isPaid
                                  ? AppColors.approved
                                  : AppColors.rejected.withOpacity(0.3),
                              borderRadius: BorderRadius.circular(
                                AppConstants.radiusSmall,
                              ),
                            ),
                            child: Text(
                              bill.isPaid ? 'Paid' : 'Unpaid',
                              style: AppTextStyles.bodySmall.copyWith(
                                color: bill.isPaid
                                    ? AppColors.approvedText
                                    : AppColors.rejectedText,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const Divider(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Due: ${DateFormat('MM/dd/yyyy').format(bill.dueDate)}',
                        style: AppTextStyles.bodySmall,
                      ),
                      if (!bill.isPaid)
                        ElevatedButton(
                          onPressed: () {
                            // Mark bill as paid
                            provider.updateBillInClaim(
                              claim.id,
                              bill.id,
                              bill.copyWith(isPaid: true),
                            );
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 8,
                            ),
                          ),
                          child: const Text('Pay Bills'),
                        ),
                    ],
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}

Widget _buildBottomNavigationBar(BuildContext context) {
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
      currentIndex: 1,
      items: const [
        BottomNavigationBarItem(
          icon: Icon(Icons.dashboard),
          label: 'Dashboard',
        ),
        BottomNavigationBarItem(icon: Icon(Icons.receipt_long), label: 'Bills'),
        BottomNavigationBarItem(icon: Icon(Icons.payment), label: 'Advances'),
        BottomNavigationBarItem(
          icon: Icon(Icons.payments),
          label: 'Settlements',
        ),
        BottomNavigationBarItem(icon: Icon(Icons.settings), label: 'Settings'),
      ],
      onTap: (index) {
        switch (index) {
          case 0:
            Navigator.of(context).pushReplacementNamed('/dashboard');
            break;
          case 1:
            // Already on bills
            break;
          case 2:
            Navigator.of(context).pushReplacementNamed('/advances');
            break;
          case 3:
            Navigator.of(context).pushReplacementNamed('/settlements');
            break;
          case 4:
            Navigator.of(context).pushReplacementNamed('/settings');
            break;
        }
      },
    ),
  );
}