import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:image_picker/image_picker.dart';
import '../../providers/claim_provider.dart';
import '../../models/claim_model.dart';
import '../../models/bill_model.dart';
import '../../models/advance_model.dart';
import '../../utils/app_colors.dart';
import '../../utils/app_text_styles.dart';
import '../../utils/constants.dart';
import '../../models/settlement_model.dart';
import 'dart:typed_data';
import 'dart:io' if (dart.library.html) 'dart:html' as html;
import 'package:universal_io/io.dart';

class EnhancedCreateClaimScreen extends StatefulWidget {
  final String? claimId;

  const EnhancedCreateClaimScreen({Key? key, this.claimId}) : super(key: key);

  @override
  State<EnhancedCreateClaimScreen> createState() =>
      _EnhancedCreateClaimScreenState();
}

class _EnhancedCreateClaimScreenState extends State<EnhancedCreateClaimScreen> {
  final _formKey = GlobalKey<FormState>();
  final _patientNameController = TextEditingController();
  final _claimDateController = TextEditingController();
  final ImagePicker _imagePicker = ImagePicker();

  String? _selectedHospital;
  DateTime? _claimDate;
  final List<BillItem> _billItems = [];
  final List<Advance> _advances = [];
  final List<ClaimSettlement> _settlements = [];
  bool _isEditMode = false;

  @override
  void initState() {
    super.initState();
    _claimDate = DateTime.now();
    _claimDateController.text = DateFormat('MM/dd/yyyy').format(_claimDate!);

    if (widget.claimId != null) {
      _isEditMode = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _loadClaimData();
      });
    }
  }

  void _loadClaimData() {
    final provider = Provider.of<ClaimProvider>(context, listen: false);
    final claim = provider.getClaimById(widget.claimId!);

    if (claim != null) {
      _patientNameController.text = claim.patientName;
      _selectedHospital = claim.hospitalName;
      _claimDate = claim.claimDate;
      _claimDateController.text = DateFormat('MM/dd/yyyy').format(_claimDate!);

      for (var bill in claim.bills) {
        _billItems.add(BillItem(
          id: bill.id,
          name: bill.name,
          amount: bill.amount,
          billDate: bill.billDate,
          dueDate: bill.dueDate,
          imagePath: bill.imagePath,
        ));
      }

      _advances.addAll(claim.advances);
      _settlements.addAll(claim.settlements);
      setState(() {});
    }
  }

  @override
  void dispose() {
    _patientNameController.dispose();
    _claimDateController.dispose();
    super.dispose();
  }

  double get totalBills => _billItems.fold(0, (sum, item) => sum + item.amount);
  double get totalAdvances => _advances.fold(0, (sum, adv) => sum + adv.amount);
  double get totalSettlements =>
      _settlements.fold(0, (sum, set) => sum + set.amount);
  double get pendingAmount => totalBills - totalAdvances - totalSettlements;

  void _addBillItem() {
    showDialog(
      context: context,
      builder: (context) => _AddBillItemDialog(
        imagePicker: _imagePicker,
        onAdd: (billItem) {
          setState(() {
            _billItems.add(billItem);
          });
        },
      ),
    );
  }

  void _editBillItem(int index) {
    showDialog(
      context: context,
      builder: (context) => _AddBillItemDialog(
        billItem: _billItems[index],
        imagePicker: _imagePicker,
        onAdd: (billItem) {
          setState(() {
            _billItems[index] = billItem;
          });
        },
      ),
    );
  }

  void _deleteBillItem(int index) {
    setState(() {
      _billItems.removeAt(index);
    });
  }

  void _addAdvance() {
    showDialog(
      context: context,
      builder: (context) => _AddAdvanceDialog(
        onAdd: (advance) {
          setState(() {
            _advances.add(advance);
          });
        },
      ),
    );
  }

  void _addSettlement() {
    showDialog(
      context: context,
      builder: (context) => _AddSettlementDialog(
        onAdd: (settlement) {
          setState(() {
            _settlements.add(settlement);
          });
        },
      ),
    );
  }

  void _saveClaim({bool asDraft = false}) {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    if (_selectedHospital == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a hospital/clinic')),
      );
      return;
    }

    if (_billItems.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please add at least one bill item')),
      );
      return;
    }

    final provider = Provider.of<ClaimProvider>(context, listen: false);

    final bills = _billItems
        .map((item) => Bill(
              id: item.id,
              name: item.name,
              amount: item.amount,
              billDate: item.billDate,
              dueDate: item.dueDate,
              imagePath: item.imagePath,
            ))
        .toList();

    final claim = Claim(
      id: widget.claimId ?? DateTime.now().millisecondsSinceEpoch.toString(),
      patientName: _patientNameController.text,
      hospitalName: _selectedHospital!,
      claimDate: _claimDate!,
      status: asDraft ? ClaimStatus.draft : ClaimStatus.submitted,
      bills: bills,
      advances: _advances,
      settlements: _settlements,
    );

    if (_isEditMode) {
      provider.updateClaim(widget.claimId!, claim);
    } else {
      provider.addClaim(claim);
    }

    Navigator.of(context).pop();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(asDraft
            ? 'Claim saved as draft'
            : 'Claim ${_isEditMode ? 'updated' : 'created'} successfully'),
        backgroundColor: AppColors.success,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(_isEditMode ? 'Edit Claim' : 'New Claim'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: Form(
        key: _formKey,
        child: Column(
          children: [
            Container(
              color: AppColors.primary,
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => _saveClaim(asDraft: true),
                      icon: const Icon(Icons.save),
                      label: const Text('Save as Draft'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.white,
                        side: const BorderSide(color: Colors.white),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () => _saveClaim(asDraft: false),
                      icon: const Icon(Icons.send),
                      label: const Text('Submit Claim'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: AppColors.primary,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildHospitalSelection(),
                    const SizedBox(height: 16),
                    _buildPatientName(),
                    const SizedBox(height: 16),
                    _buildClaimDate(),
                    const SizedBox(height: 24),
                    _buildBillsAndAdvances(),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHospitalSelection() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Hospital/Clinic', style: AppTextStyles.h4),
                const Icon(Icons.more_horiz, color: AppColors.textSecondary),
              ],
            ),
          ),
          const Divider(height: 1),
          ListTile(
            title: Text(
              _selectedHospital ?? 'Select Hospital or Clinic',
              style: AppTextStyles.bodyMedium.copyWith(
                color: _selectedHospital == null
                    ? AppColors.textLight
                    : AppColors.textPrimary,
              ),
            ),
            trailing: const Icon(Icons.arrow_forward_ios, size: 16),
            onTap: () {
              showModalBottomSheet(
                context: context,
                builder: (context) => Container(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text('Select Hospital/Clinic', style: AppTextStyles.h4),
                      const SizedBox(height: 16),
                      ...AppConstants.hospitals.map((hospital) => ListTile(
                            title: Text(hospital),
                            trailing: _selectedHospital == hospital
                                ? const Icon(Icons.check,
                                    color: AppColors.primary)
                                : null,
                            onTap: () {
                              setState(() {
                                _selectedHospital = hospital;
                              });
                              Navigator.pop(context);
                            },
                          )),
                    ],
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildPatientName() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Patient Name', style: AppTextStyles.h4),
          const SizedBox(height: 12),
          TextFormField(
            controller: _patientNameController,
            decoration: InputDecoration(
              hintText: 'Name',
              suffixIcon: const Icon(Icons.arrow_forward_ios, size: 16),
              filled: true,
              fillColor: AppColors.background,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: BorderSide.none,
              ),
            ),
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Please enter patient name';
              }
              return null;
            },
          ),
        ],
      ),
    );
  }

  Widget _buildClaimDate() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Claim Date', style: AppTextStyles.h4),
          const SizedBox(height: 12),
          TextFormField(
            controller: _claimDateController,
            readOnly: true,
            decoration: InputDecoration(
              suffixIcon:
                  const Icon(Icons.calendar_today, color: AppColors.primary),
              filled: true,
              fillColor: AppColors.background,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: BorderSide.none,
              ),
            ),
            onTap: () async {
              final date = await showDatePicker(
                context: context,
                initialDate: _claimDate ?? DateTime.now(),
                firstDate: DateTime(2020),
                lastDate: DateTime.now(),
              );
              if (date != null) {
                setState(() {
                  _claimDate = date;
                  _claimDateController.text =
                      DateFormat('MM/dd/yyyy').format(date);
                });
              }
            },
          ),
        ],
      ),
    );
  }

  Widget _buildBillsAndAdvances() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Bills & Advances', style: AppTextStyles.h4),
          const SizedBox(height: 16),
          ..._billItems.asMap().entries.map((entry) {
            final index = entry.key;
            final item = entry.value;
            return _buildBillItemCard(item, index);
          }),
          if (_billItems.isNotEmpty) const SizedBox(height: 12),
          TextButton.icon(
            onPressed: _addBillItem,
            icon: const Icon(Icons.add_circle_outline),
            label: const Text('Add Bill Item'),
            style: TextButton.styleFrom(foregroundColor: AppColors.primary),
          ),
          if (_billItems.isEmpty)
            Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 20),
                child: Column(
                  children: [
                    Icon(Icons.receipt_long,
                        size: 48, color: AppColors.greyLight),
                    const SizedBox(height: 8),
                    Text(
                      'No bill items added',
                      style: AppTextStyles.bodyMedium
                          .copyWith(color: AppColors.textSecondary),
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton.icon(
                      onPressed: _addBillItem,
                      icon: const Icon(Icons.add),
                      label: const Text('Add Bill Item'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          if (_billItems.isNotEmpty) ...[
            const SizedBox(height: 16),
            const Divider(),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('\$${totalBills.toStringAsFixed(0)}',
                    style: AppTextStyles.h3),
              ],
            ),
            const SizedBox(height: 16),
            _buildAdvanceRow('Advance Paid:', totalAdvances),
            const SizedBox(height: 8),
            _buildSettlementRow('Settlement Amount:', totalSettlements),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.rejected.withOpacity(0.9),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Pending Amount:',
                    style: AppTextStyles.bodyLarge.copyWith(
                      fontWeight: FontWeight.bold,
                      color: AppColors.white,
                    ),
                  ),
                  Text(
                    '\$${pendingAmount.toStringAsFixed(0)}',
                    style: AppTextStyles.amountLarge.copyWith(
                      color: AppColors.white,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildBillItemCard(BillItem item, int index) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Platform-specific image preview
          PlatformImageWidget(
            imagePath: item.imagePath,
            width: 50,
            height: 50,
            errorWidget: _buildImageErrorWidget(item.name),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(item.name,
                    style: AppTextStyles.bodyLarge
                        .copyWith(fontWeight: FontWeight.w600)),
                const SizedBox(height: 4),
                Row(
                  children: [
                    const Icon(Icons.calendar_today,
                        size: 12, color: AppColors.textSecondary),
                    const SizedBox(width: 4),
                    Text(
                      DateFormat('MM/dd/yyyy').format(item.billDate),
                      style: AppTextStyles.bodySmall,
                    ),
                  ],
                ),
                if (item.imagePath != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Row(
                      children: [
                        const Icon(Icons.image,
                            size: 12, color: AppColors.success),
                        const SizedBox(width: 4),
                        Text(
                          'Image attached',
                          style: AppTextStyles.bodySmall.copyWith(
                            color: AppColors.success,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
          Text(
            '\$${item.amount.toStringAsFixed(0)}',
            style: AppTextStyles.amountMedium.copyWith(
              color: AppColors.primary,
            ),
          ),
          const SizedBox(width: 4),
          PopupMenuButton(
            icon: const Icon(Icons.more_vert, size: 20),
            itemBuilder: (context) => [
              const PopupMenuItem(value: 'edit', child: Text('Edit')),
              const PopupMenuItem(value: 'delete', child: Text('Delete')),
            ],
            onSelected: (value) {
              if (value == 'edit') {
                _editBillItem(index);
              } else if (value == 'delete') {
                _deleteBillItem(index);
              }
            },
          ),
        ],
      ),
    );
  }

  Widget _buildImageErrorWidget(String billName) {
    return Container(
      width: 50,
      height: 50,
      decoration: BoxDecoration(
        color: AppColors.primary.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Icon(
        _getBillIcon(billName),
        color: AppColors.primary,
        size: 20,
      ),
    );
  }

  Widget _buildAdvanceRow(String label, double amount) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: AppTextStyles.bodyMedium),
        Row(
          children: [
            Text(
              '\$${amount.toStringAsFixed(0)}',
              style: AppTextStyles.amountMedium.copyWith(
                color: const Color.fromARGB(255, 17, 17, 17),
              ),
            ),
            const SizedBox(width: 8),
            IconButton(
              onPressed: _addAdvance,
              icon: const Icon(Icons.arrow_forward_ios, size: 16),
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildSettlementRow(String label, double amount) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: AppTextStyles.bodyMedium),
        Row(
          children: [
            Text(
              '\$${amount.toStringAsFixed(0)}',
              style: AppTextStyles.amountMedium.copyWith(
                color: AppColors.success,
              ),
            ),
            const SizedBox(width: 8),
            IconButton(
              onPressed: _addSettlement,
              icon: const Icon(Icons.arrow_forward_ios, size: 16),
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(),
            ),
          ],
        ),
      ],
    );
  }

  IconData _getBillIcon(String name) {
    if (name.toLowerCase().contains('x-ray') ||
        name.toLowerCase().contains('xray')) {
      return Icons.medical_services;
    } else if (name.toLowerCase().contains('medication') ||
        name.toLowerCase().contains('pharmacy')) {
      return Icons.medication;
    } else if (name.toLowerCase().contains('lab') ||
        name.toLowerCase().contains('test')) {
      return Icons.biotech;
    } else if (name.toLowerCase().contains('room') ||
        name.toLowerCase().contains('bed')) {
      return Icons.hotel;
    }
    return Icons.receipt;
  }
}

// Platform-agnostic image widget
class PlatformImageWidget extends StatelessWidget {
  final String? imagePath;
  final double width;
  final double height;
  final Widget errorWidget;

  const PlatformImageWidget({
    Key? key,
    required this.imagePath,
    required this.width,
    required this.height,
    required this.errorWidget,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    if (imagePath == null) {
      return Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: AppColors.primary.withOpacity(0.1),
          shape: BoxShape.circle,
        ),
        child: const Icon(
          Icons.receipt,
          color: AppColors.primary,
          size: 20,
        ),
      );
    }

    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.greyLight),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: kIsWeb
            ? Image.network(
                imagePath!,
                width: width,
                height: height,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) => errorWidget,
              )
            : Image.file(
                File(imagePath!),
                width: width,
                height: height,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) => errorWidget,
              ),
      ),
    );
  }
}

// Bill Item class with image support
class BillItem {
  final String id;
  final String name;
  final double amount;
  final DateTime billDate;
  final DateTime dueDate;
  final String? imagePath;

  BillItem({
    String? id,
    required this.name,
    required this.amount,
    required this.billDate,
    required this.dueDate,
    this.imagePath,
  }) : id = id ?? DateTime.now().millisecondsSinceEpoch.toString();
}

// Add Bill Item Dialog with Image Picker
class _AddBillItemDialog extends StatefulWidget {
  final BillItem? billItem;
  final Function(BillItem) onAdd;
  final ImagePicker imagePicker;

  const _AddBillItemDialog({
    this.billItem,
    required this.onAdd,
    required this.imagePicker,
  });

  @override
  State<_AddBillItemDialog> createState() => _AddBillItemDialogState();
}

class _AddBillItemDialogState extends State<_AddBillItemDialog> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _amountController = TextEditingController();
  final _billDateController = TextEditingController();
  DateTime? _billDate;
  DateTime? _dueDate;
  String? _imagePath;

  @override
  void initState() {
    super.initState();
    if (widget.billItem != null) {
      _nameController.text = widget.billItem!.name;
      _amountController.text = widget.billItem!.amount.toString();
      _billDate = widget.billItem!.billDate;
      _dueDate = widget.billItem!.dueDate;
      _imagePath = widget.billItem!.imagePath;
      _billDateController.text = DateFormat('MM/dd/yyyy').format(_billDate!);
    } else {
      _billDate = DateTime.now();
      _dueDate = DateTime.now().add(const Duration(days: 30));
      _billDateController.text = DateFormat('MM/dd/yyyy').format(_billDate!);
    }
  }

  Future<void> _pickImage(ImageSource source) async {
    try {
      final XFile? image = await widget.imagePicker.pickImage(
        source: source,
        maxWidth: 1920,
        maxHeight: 1080,
        imageQuality: 85,
      );

      if (image != null) {
        setState(() {
          _imagePath = image.path;
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to pick image: $e')),
        );
      }
    }
  }

  void _showImageSourceDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Select Image Source'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.camera_alt, color: AppColors.primary),
              title: const Text('Camera'),
              onTap: () {
                Navigator.pop(context);
                _pickImage(ImageSource.camera);
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_library, color: AppColors.primary),
              title: const Text('Gallery'),
              onTap: () {
                Navigator.pop(context);
                _pickImage(ImageSource.gallery);
              },
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.billItem == null ? 'Add Bill Item' : 'Edit Bill Item'),
      content: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: 'Bill Name',
                  hintText: 'X-Ray, Medications, etc.',
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter bill name';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _amountController,
                decoration: const InputDecoration(
                  labelText: 'Amount',
                  prefixText: '\$',
                ),
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter amount';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _billDateController,
                decoration: const InputDecoration(
                  labelText: 'Bill Date',
                  suffixIcon: Icon(Icons.calendar_today),
                ),
                readOnly: true,
                onTap: () async {
                  final date = await showDatePicker(
                    context: context,
                    initialDate: _billDate!,
                    firstDate: DateTime(2020),
                    lastDate: DateTime.now(),
                  );
                  if (date != null) {
                    setState(() {
                      _billDate = date;
                      _billDateController.text =
                          DateFormat('MM/dd/yyyy').format(date);
                    });
                  }
                },
              ),
              const SizedBox(height: 16),
              // Image upload section
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Bill Image (Optional)',
                    style: AppTextStyles.bodyMedium.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 8),
                  if (_imagePath != null)
                    Stack(
                      children: [
                        Container(
                          constraints: const BoxConstraints(
                            maxHeight: 200,
                            minHeight: 150,
                          ),
                          width: double.infinity,
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: kIsWeb
                                ? Image.network(
                                    _imagePath!,
                                    fit: BoxFit.cover,
                                    errorBuilder: (context, error, stackTrace) {
                                      return _buildImageErrorPlaceholder();
                                    },
                                  )
                                : Image.file(
                                    File(_imagePath!),
                                    fit: BoxFit.cover,
                                    errorBuilder: (context, error, stackTrace) {
                                      return _buildImageErrorPlaceholder();
                                    },
                                  ),
                          ),
                        ),
                        Positioned(
                          top: 8,
                          right: 8,
                          child: IconButton(
                            onPressed: () {
                              setState(() {
                                _imagePath = null;
                              });
                            },
                            icon: const Icon(Icons.close),
                            style: IconButton.styleFrom(
                              backgroundColor: AppColors.error,
                              foregroundColor: Colors.white,
                            ),
                          ),
                        ),
                      ],
                    )
                  else
                    OutlinedButton.icon(
                      onPressed: _showImageSourceDialog,
                      icon: const Icon(Icons.add_a_photo),
                      label: const Text('Add Bill Image'),
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size(double.infinity, 50),
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: () {
            if (_formKey.currentState!.validate()) {
              final billItem = BillItem(
                id: widget.billItem?.id,
                name: _nameController.text,
                amount: double.parse(_amountController.text),
                billDate: _billDate!,
                dueDate: _dueDate!,
                imagePath: _imagePath,
              );
              widget.onAdd(billItem);
              Navigator.pop(context);
            }
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primary,
            foregroundColor: Colors.white,
          ),
          child: const Text('Save'),
        ),
      ],
    );
  }

  Widget _buildImageErrorPlaceholder() {
    return Container(
      height: 150,
      color: AppColors.greyLight.withOpacity(0.2),
      child: const Center(
        child: Icon(Icons.broken_image, size: 40, color: AppColors.greyLight),
      ),
    );
  }
}

// Add Advance Dialog
class _AddAdvanceDialog extends StatefulWidget {
  final Function(Advance) onAdd;

  const _AddAdvanceDialog({required this.onAdd});

  @override
  State<_AddAdvanceDialog> createState() => _AddAdvanceDialogState();
}

class _AddAdvanceDialogState extends State<_AddAdvanceDialog> {
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Add Advance Payment'),
      content: Form(
        key: _formKey,
        child: TextFormField(
          controller: _amountController,
          decoration: const InputDecoration(
            labelText: 'Amount',
            prefixText: '\$',
          ),
          keyboardType: TextInputType.number,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'Please enter amount';
            }
            return null;
          },
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: () {
            if (_formKey.currentState!.validate()) {
              final advance = Advance(
                id: DateTime.now().millisecondsSinceEpoch.toString(),
                name: 'Advance Paid',
                amount: double.parse(_amountController.text),
                date: DateTime.now(),
              );
              widget.onAdd(advance);
              Navigator.pop(context);
            }
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primary,
            foregroundColor: Colors.white,
          ),
          child: const Text('Add'),
        ),
      ],
    );
  }
}

// Add Settlement Dialog
class _AddSettlementDialog extends StatefulWidget {
  final Function(ClaimSettlement) onAdd;

  const _AddSettlementDialog({required this.onAdd});

  @override
  State<_AddSettlementDialog> createState() => _AddSettlementDialogState();
}

class _AddSettlementDialogState extends State<_AddSettlementDialog> {
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();
  final _descriptionController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Add Settlement'),
      content: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _amountController,
                decoration: const InputDecoration(
                  labelText: 'Amount',
                  prefixText: '\$',
                ),
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter amount';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _descriptionController,
                decoration: const InputDecoration(
                  labelText: 'Description',
                  hintText: 'Settlement details...',
                ),
                maxLines: 3,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter description';
                  }
                  return null;
                },
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: () {
            if (_formKey.currentState!.validate()) {
              final settlement = ClaimSettlement(
                id: DateTime.now().millisecondsSinceEpoch.toString(),
                description: _descriptionController.text,
                amount: double.parse(_amountController.text),
                date: DateTime.now(),
              );
              widget.onAdd(settlement);
              Navigator.pop(context);
            }
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primary,
            foregroundColor: Colors.white,
          ),
          child: const Text('Add'),
        ),
      ],
    );
  }
}