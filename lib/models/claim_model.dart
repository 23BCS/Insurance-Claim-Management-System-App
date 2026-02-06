import 'bill_model.dart';
import 'advance_model.dart';
import 'settlement_model.dart';

enum ClaimStatus {
  draft,
  submitted,
  approved,
  rejected,
  partiallySettled,
}

class Claim {
  final String id;
  final String patientName;
  final String hospitalName;
  final DateTime claimDate;
  ClaimStatus status;
  final List<Bill> bills;
  final List<Advance> advances;
  final List<ClaimSettlement> settlements;
  String? rejectionReason; 

  Claim({
    required this.id,
    required this.patientName,
    required this.hospitalName,
    required this.claimDate,
    this.status = ClaimStatus.draft,
    this.rejectionReason, 
    List<Bill>? bills,
    List<Advance>? advances,
    List<ClaimSettlement>? settlements,
  })  : bills = bills ?? [],
        advances = advances ?? [],
        settlements = settlements ?? [];

  // Calculate total bills
  double get totalBills {
    return bills.fold<double>(0.0, (sum, bill) => sum + bill.amount);
  }

  // Calculate total advances
  double get totalAdvances {
    return advances.fold<double>(0.0, (sum, advance) => sum + advance.amount);
  }

  // Calculate total settlements
  double get totalSettlements {
    return settlements.fold<double>(0.0, (sum, settlement) => sum + settlement.amount);
  }

  // Calculate pending amount
  double get pendingAmount {
    return totalBills - totalAdvances - totalSettlements;
  }

  // Calculate total claim amount
  double get totalAmount {
    return totalBills;
  }

  
  String get statusString {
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

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'patientName': patientName,
      'hospitalName': hospitalName,
      'claimDate': claimDate.toIso8601String(),
      'status': status.index,
      'rejectionReason': rejectionReason, 
      'bills': bills.map((b) => b.toJson()).toList(),
      'advances': advances.map((a) => a.toJson()).toList(),
      'settlements': settlements.map((s) => s.toJson()).toList(),
    };
  }

  factory Claim.fromJson(Map<String, dynamic> json) {
    return Claim(
      id: json['id'] as String,
      patientName: json['patientName'] as String,
      hospitalName: json['hospitalName'] as String,
      claimDate: DateTime.parse(json['claimDate'] as String),
      status: ClaimStatus.values[json['status'] as int],
      rejectionReason: json['rejectionReason'] as String?,
      bills: (json['bills'] as List<dynamic>?)
              ?.map((b) => Bill.fromJson(b as Map<String, dynamic>))
              .toList() ??
          [],
      advances: (json['advances'] as List<dynamic>?)
              ?.map((a) => Advance.fromJson(a as Map<String, dynamic>))
              .toList() ??
          [],
      settlements: (json['settlements'] as List<dynamic>?)
              ?.map((s) => ClaimSettlement.fromJson(s as Map<String, dynamic>))
              .toList() ??
          [],
    );
  }

  Claim copyWith({
    String? id,
    String? patientName,
    String? hospitalName,
    DateTime? claimDate,
    ClaimStatus? status,
    String? rejectionReason, 
    List<Bill>? bills,
    List<Advance>? advances,
    List<ClaimSettlement>? settlements,
  }) {
    return Claim(
      id: id ?? this.id,
      patientName: patientName ?? this.patientName,
      hospitalName: hospitalName ?? this.hospitalName,
      claimDate: claimDate ?? this.claimDate,
      status: status ?? this.status,
      rejectionReason: rejectionReason ?? this.rejectionReason, 
      bills: bills ?? this.bills,
      advances: advances ?? this.advances,
      settlements: settlements ?? this.settlements,
    );
  }
}