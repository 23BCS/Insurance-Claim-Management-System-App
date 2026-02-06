import 'package:flutter/foundation.dart';
import '../models/claim_model.dart';
import '../models/bill_model.dart';
import '../models/advance_model.dart';
import '../models/settlement_model.dart';

class ClaimProvider with ChangeNotifier {
  final List<Claim> _claims = [];

  List<Claim> get claims => _claims;

  // Get claims by status
  List<Claim> get draftClaims =>
      _claims.where((c) => c.status == ClaimStatus.draft).toList();

  List<Claim> get submittedClaims =>
      _claims.where((c) => c.status == ClaimStatus.submitted).toList();

  List<Claim> get approvedClaims =>
      _claims.where((c) => c.status == ClaimStatus.approved).toList();

  List<Claim> get rejectedClaims =>
      _claims.where((c) => c.status == ClaimStatus.rejected).toList();

  List<Claim> get partiallySettledClaims =>
      _claims.where((c) => c.status == ClaimStatus.partiallySettled).toList();

  // Get pending claims (submitted + approved)
  List<Claim> get pendingClaims => _claims
      .where((c) =>
          c.status == ClaimStatus.submitted ||
          c.status == ClaimStatus.approved)
      .toList();

  // Calculate total pending amount
  double get totalPendingAmount {
    return pendingClaims.fold(0, (sum, claim) => sum + claim.pendingAmount);
  }

  // Add new claim
  void addClaim(Claim claim) {
    _claims.add(claim);
    notifyListeners();
  }

  // Update dashboard counts automatically
  void updateClaim(String id, Claim updatedClaim) {
    final index = _claims.indexWhere((c) => c.id == id);
    if (index != -1) {
      _claims[index] = updatedClaim;
      notifyListeners(); 
    }
  }

  // Delete claim
  void deleteClaim(String id) {
    _claims.removeWhere((c) => c.id == id);
    notifyListeners();
  }

  // Update claim status
  void updateClaimStatus(String claimId, ClaimStatus newStatus, {String? rejectionReason}) {
  final index = _claims.indexWhere((c) => c.id == claimId);
  if (index != -1) {
    _claims[index].status = newStatus;
    if (rejectionReason != null) {
      _claims[index].rejectionReason = rejectionReason;
    }
    notifyListeners();
  }
}

  // Add bill to claim
  void addBillToClaim(String claimId, Bill bill) {
    final index = _claims.indexWhere((c) => c.id == claimId);
    if (index != -1) {
      final claim = _claims[index];
      final updatedBills = List<Bill>.from(claim.bills)..add(bill);
      _claims[index] = claim.copyWith(bills: updatedBills);
      notifyListeners();
    }
  }

  // Update bill in claim
  void updateBillInClaim(String claimId, String billId, Bill updatedBill) {
    final claimIndex = _claims.indexWhere((c) => c.id == claimId);
    if (claimIndex != -1) {
      final claim = _claims[claimIndex];
      final billIndex = claim.bills.indexWhere((b) => b.id == billId);
      if (billIndex != -1) {
        final updatedBills = List<Bill>.from(claim.bills);
        updatedBills[billIndex] = updatedBill;
        _claims[claimIndex] = claim.copyWith(bills: updatedBills);
        notifyListeners();
      }
    }
  }

  // Delete bill from claim
  void deleteBillFromClaim(String claimId, String billId) {
    final claimIndex = _claims.indexWhere((c) => c.id == claimId);
    if (claimIndex != -1) {
      final claim = _claims[claimIndex];
      final updatedBills = claim.bills.where((b) => b.id != billId).toList();
      _claims[claimIndex] = claim.copyWith(bills: updatedBills);
      notifyListeners();
    }
  }

  // Add advance to claim
  void addAdvanceToClaim(String claimId, Advance advance) {
    final index = _claims.indexWhere((c) => c.id == claimId);
    if (index != -1) {
      final claim = _claims[index];
      final updatedAdvances = List<Advance>.from(claim.advances)..add(advance);
      _claims[index] = claim.copyWith(advances: updatedAdvances);
      notifyListeners();
    }
  }

  // Add settlement to claim
  void addSettlementToClaim(String claimId, ClaimSettlement settlement) {
    final index = _claims.indexWhere((c) => c.id == claimId);
    if (index != -1) {
      final claim = _claims[index];
      final updatedSettlements = List<ClaimSettlement>.from(claim.settlements)
        ..add(settlement);
      _claims[index] = claim.copyWith(settlements: updatedSettlements);
      
      // Update status to partially settled if applicable
      if (claim.pendingAmount > 0 && claim.totalSettlements > 0) {
        _claims[index] = _claims[index].copyWith(
          status: ClaimStatus.partiallySettled,
        );
      }
      notifyListeners();
    }
  }

  // Get claim by ID
  Claim? getClaimById(String id) {
    try {
      return _claims.firstWhere((c) => c.id == id);
    } catch (e) {
      return null;
    }
  }

  // Get count by status
  int getCountByStatus(ClaimStatus status) {
    return _claims.where((c) => c.status == status).length;
  }

  // Calculate totals automatically
  double getTotalBills(String claimId) {
    final claim = getClaimById(claimId);
    return claim?.totalBills ?? 0;
  }

  double getPendingAmount(String claimId) {
    final claim = getClaimById(claimId);
    if (claim == null) return 0;
    return claim.totalBills - claim.totalAdvances - claim.totalSettlements;
  }

  // Approve claim
  void approveClaim(String id) {
    updateClaimStatus(id, ClaimStatus.approved);
  
  }
}