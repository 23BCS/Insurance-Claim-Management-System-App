# 🏥 Insurance Claim Management System

A comprehensive Flutter mobile application for managing medical insurance claims with bill tracking, image uploads, and settlement processing.

---
## ✨✨Hosted
https://insurance-claim-management-system-a.vercel.app/
- - - - - - 
## 📋 Table of Contents

- [Overview](#overview)
- [Features](#features)
- [Project Structure](#project-structure)
- [Workflow & Architecture](#workflow--architecture)
- [Installation](#installation)
- [Usage Guide](#usage-guide)
- [Technical Details](#technical-details)
- [Screenshots](#screenshots)
- [Future Enhancements](#future-enhancements)

---

## 🎯 Overview

This application streamlines the insurance claim process by providing a complete digital solution for creating, tracking, and managing health insurance claims. Built with Flutter and Provider state management, it offers an intuitive interface for both claim submitters and administrators.

### Key Highlights
- 📱 Cross-platform (iOS & Android)
- 📸 Bill image upload via camera/gallery
- 📊 Real-time claim tracking
- 💰 Automatic pending amount calculation
- 🔄 Complete status workflow management
- ⚠️ Rejection reason tracking
- 📈 Dashboard with analytics

---

## ✨ Features

### 🏠 Dashboard
- **Claim Statistics**: View counts for Draft, Submitted, Approved, and Rejected claims
- **Pending Amount Tracker**: Real-time display of total pending amounts
- **Status Filters**: Filter claims by Pending, Approved, or All
- **Quick Actions**: Create new claim, view details, edit, or delete
- **Rejection Indicators**: Visual warnings for rejected claims with reasons

### 📝 Claim Management
- **Create Claims**: Multi-step claim creation with validation
- **Edit Claims**: Modify draft claims before submission
- **Save Drafts**: Save work-in-progress claims
- **Submit Claims**: Submit claims for review
- **Delete Claims**: Remove unwanted claims with confirmation

### 🧾 Bill Management
- **Multiple Bills**: Add unlimited bills per claim
- **Bill Images**: Upload bill photos from camera or gallery
- **Image Preview**: View bill images in full-screen mode
- **Bill Details**: Track bill date, due date, amount
- **Payment Status**: Mark bills as paid/unpaid

### 💵 Advance & Settlement Tracking
- **Advance Payments**: Record advance payments received
- **Settlements**: Track settlement amounts with descriptions
- **Automatic Calculations**: Real-time pending amount updates
- **Settlement History**: View all settlements with dates

### 🔄 Status Management
- **Status Workflow**: Draft → Submitted → Approved/Rejected → Settled
- **Visual Stepper**: Progress indicator showing claim status
- **Status Actions**: Context-aware buttons (Submit, Approve, Reject, Settle)
- **Rejection Reasons**: Predefined reasons with custom option

### 🔔 Notifications
- **Claim Updates**: Visual notification badges
- **Status Changes**: Alerts for claim approvals/rejections
- **Payment Processing**: Notifications for settlements

---

## 🏗️ Project Structure

```
lib/
├── main.dart                          # App entry point with Provider setup
│
├── routes/
│   └── app_routes.dart               # Centralized route configuration
│
├── models/                            # Data models
│   ├── claim_model.dart              # Claim with rejectionReason field
│   ├── bill_model.dart               # Bill with imagePath field
│   ├── advance_model.dart            # Advance payment model
│   └── settlement_model.dart         # Settlement model
│
├── providers/                         # State management
│   └── claim_provider.dart           # ClaimProvider with CRUD operations
│
├── screens/                           # UI screens
│   ├── dashboard/
│   │   └── dashboard_screen.dart     # Main dashboard with filtering
│   │
│   ├── claim/
│   │   ├── create_claim_screen.dart  # Create/edit with image upload
│   │   ├── claim_detail_screen.dart  # Details with rejection dialog
│   │   └── widgets/
│   │       ├── claim_info_card.dart  # Claim summary card
│   │       └── status_stepper.dart   # Visual status indicator
│   │
│   ├── bills/
│   │   └── bills_screen.dart         # All bills with filters
│   │
│   ├── advances/
│   │   └── advances_screen.dart      # Advance payments view
│   │
│   ├── settlements/
│   │   └── settlements_screen.dart   # Settlement tracking
│   │
│   └── settings/
│       └── settings_screen.dart      # App settings
│
├── widgets/                           # Reusable widgets
│   ├── summary_card.dart             # Dashboard status cards
│   ├── status_badge.dart             # Status indicator badges
│   └── empty_card.dart               # Empty state widget
│
└── utils/                             # Utilities
    ├── app_colors.dart               # Color constants
    ├── app_text_styles.dart          # Typography styles
    └── constants.dart                # App constants (hospitals, etc.)
```

---

## 🔄 Workflow & Architecture

### Application Flow Diagram

```
┌─────────────────────────────────────────────────────────┐
│                     USER OPENS APP                       │
└─────────────────────────────────────────────────────────┘
                           ↓
┌─────────────────────────────────────────────────────────┐
│                      DASHBOARD                           │
│  ┌─────────┬─────────┬─────────┬─────────┐              │
│  │ Draft:2 │ Subm:1  │ Appr:3  │ Rej:1   │              │
│  └─────────┴─────────┴─────────┴─────────┘              │
│                                                          │
│  Pending Amount: $1,500                                  │
│                                                          │
│  [Filters: Pending | Approved | All]                    │
│                                                          │
│  📋 Claim Cards with Status Badges                       │
│  ⚠️ Rejection reason shown on rejected claims           │
└─────────────────────────────────────────────────────────┘
       ↓ Tap "New Claim"           ↓ Tap Claim
       ↓                            ↓
┌────────────────────┐    ┌─────────────────────┐
│  CREATE CLAIM      │    │  CLAIM DETAILS      │
│                    │    │                     │
│ 1. Hospital ✓      │    │  [Status Actions]   │
│ 2. Patient Name ✓  │    │  • Submit           │
│ 3. Claim Date ✓    │    │  • Approve/Reject   │
│ 4. Add Bills       │    │  • Settle           │
│    📸 Image Upload │    │                     │
│ 5. Advances        │    │  [Tabs]             │
│ 6. Settlements     │    │  • Bills (images)   │
│                    │    │  • Advances         │
│ [Save Draft]       │    │  • Settlements      │
│ [Submit]           │    └─────────────────────┘
└────────────────────┘              ↓
       ↓                   Tap "Reject"
       ↓                            ↓
┌────────────────────┐    ┌─────────────────────┐
│  CLAIM SUBMITTED   │    │  REJECTION DIALOG   │
│  Status: Submitted │    │                     │
└────────────────────┘    │  Select Reason:     │
                          │  ○ Incomplete docs  │
                          │  ○ Exceeds limit    │
                          │  ○ Not covered      │
                          │  ○ Duplicate        │
                          │  ○ Invalid hospital │
                          │  ● Other: [_____]   │
                          │                     │
                          │  [Cancel] [Reject]  │
                          └─────────────────────┘
```

### Data Flow Architecture

```
┌──────────────┐
│   UI Layer   │  Screens, Widgets
└──────┬───────┘
       │ User Actions
       ↓
┌──────────────┐
│ Provider     │  ClaimProvider (State Management)
│  Pattern     │  • addClaim()
└──────┬───────┘  • updateClaim()
       │          • deleteClaim()
       │          • updateClaimStatus()
       ↓
┌──────────────┐
│ Data Models  │  Claim, Bill, Advance, Settlement
└──────┬───────┘
       │
       ↓
┌──────────────┐
│ Persistence  │  In-Memory (Future: SQLite/Firebase)
└──────────────┘
```

### State Management Flow

```
User Interaction (e.g., "Submit Claim")
         ↓
UI calls Provider method
         ↓
provider.updateClaimStatus(id, ClaimStatus.submitted)
         ↓
Provider updates internal state
         ↓
notifyListeners() called
         ↓
All Consumer widgets rebuild
         ↓
UI reflects new state
```

---

## 🚀 Installation

### Prerequisites
- **Flutter SDK**: >=3.0.0
- **Dart SDK**: >=3.0.0
- **Android Studio** or **Xcode**
- **Device/Emulator**

### Step-by-Step Installation

1. **Clone Repository**
```bash
git clone https://github.com/yourusername/insurance-claim-app.git
cd insurance-claim-app
```

2. **Install Dependencies**
```bash
flutter pub get
```

3. **Setup Platform Permissions**

**iOS** (`ios/Runner/Info.plist`):
```xml
<key>NSCameraUsageDescription</key>
<string>We need camera access to capture bill images</string>
<key>NSPhotoLibraryUsageDescription</key>
<string>We need photo library access to select bill images</string>
```

**Android** (`android/app/src/main/AndroidManifest.xml`):
```xml
<uses-permission android:name="android.permission.CAMERA"/>
<uses-permission android:name="android.permission.READ_EXTERNAL_STORAGE"/>
<uses-permission android:name="android.permission.WRITE_EXTERNAL_STORAGE"/>
```

4. **Run Application**
```bash
flutter run
```

5. **Build for Production**

**Android APK:**
```bash
flutter build apk --release
```

**iOS:**
```bash
flutter build ios --release
```

---

## 📖 Usage Guide

### Creating a New Claim

**Step 1: Access Create Screen**
- Open app → Dashboard
- Tap "New Claim" button (floating action button)

**Step 2: Hospital Selection**
- Tap "Select Hospital or Clinic"
- Choose from list:
  - Apollo Hospital
  - Fortis Hospital
  - Max Hospital
  - AIIMS
  - Manipal Hospital

**Step 3: Patient Information**
- Enter patient name
- Select claim date (defaults to today)

**Step 4: Add Bills**
- Tap "Add Bill Item"
- Enter bill details:
  - Bill name (e.g., "X-Ray", "Medications")
  - Amount
  - Bill date
- **Upload Image** (Optional):
  - Tap "Add Bill Image"
  - Choose Camera or Gallery
  - Image is compressed and saved
- Save bill

**Step 5: Add Advances (Optional)**
- Tap arrow next to "Advance Paid"
- Enter advance amount
- Save

**Step 6: Add Settlements (Optional)**
- Tap arrow next to "Settlement Amount"
- Enter amount and description
- Save

**Step 7: Review & Submit**
- Check pending amount calculation
- Choose action:
  - **Save as Draft**: Save for later
  - **Submit Claim**: Send for review

### Managing Claim Status

**Submitted → Approved/Rejected**
1. Open claim from dashboard
2. View claim details
3. Click status action button:
   - **Approve**: Changes status to Approved
   - **Reject**: Opens rejection dialog
     - Select predefined reason or enter custom
     - Confirm rejection
     - Rejection reason is saved and displayed

**Approved → Settled**
1. Open approved claim
2. Click "Settle" button
3. Status changes to "Partially Settled"

### Viewing Bill Images

**In Claim Details:**
1. Navigate to "Bills" tab
2. Bills with images show preview
3. Tap image to view full-screen
4. Use pinch-to-zoom in full view

### Filtering Claims

**Dashboard Filters:**
- **Pending**: Shows Draft and Submitted claims
- **Approved**: Shows only approved claims
- **All Claims**: Shows all claims regardless of status

---

## 🔧 Technical Details

### Dependencies

```yaml
dependencies:
  flutter:
    sdk: flutter
  
  # State Management
  provider: ^6.0.5
  
  # Image Handling
  image_picker: ^1.0.4
  
  # Date Formatting
  intl: ^0.18.1
  
  # UI
  cupertino_icons: ^1.0.2
```

### Data Models

**Claim Model**
```dart
class Claim {
  final String id;
  final String patientName;
  final String hospitalName;
  final DateTime claimDate;
  ClaimStatus status;
  String? rejectionReason;              // NEW FIELD
  final List<Bill> bills;
  final List<Advance> advances;
  final List<ClaimSettlement> settlements;
  
  // Computed properties
  double get totalBills {...}
  double get totalAdvances {...}
  double get totalSettlements {...}
  double get pendingAmount {...}
}
```

**Bill Model**
```dart
class Bill {
  final String id;
  final String name;
  final double amount;
  final DateTime billDate;
  final DateTime dueDate;
  final String? imagePath;              // NEW FIELD
  bool isPaid;
}
```

**Status Enum**
```dart
enum ClaimStatus {
  draft,
  submitted,
  approved,
  rejected,
  partiallySettled,
}
```

### State Management (Provider)

**ClaimProvider Methods:**
```dart
class ClaimProvider extends ChangeNotifier {
  List<Claim> _claims = [];
  
  // CRUD Operations
  void addClaim(Claim claim);
  void updateClaim(String id, Claim claim);
  void deleteClaim(String id);
  
  // Status Management
  void updateClaimStatus(String id, ClaimStatus status, {String? rejectionReason});
  
  // Getters
  Claim? getClaimById(String id);
  int getCountByStatus(ClaimStatus status);
  List<Claim> get pendingClaims;
  List<Claim> get approvedClaims;
  double get totalPendingAmount;
}
```

### Image Handling

**Image Picker Configuration:**
```dart
final ImagePicker _imagePicker = ImagePicker();

// Camera capture
await _imagePicker.pickImage(
  source: ImageSource.camera,
  maxWidth: 1920,
  maxHeight: 1080,
  imageQuality: 85,
);

// Gallery selection
await _imagePicker.pickImage(
  source: ImageSource.gallery,
  maxWidth: 1920,
  maxHeight: 1080,
  imageQuality: 85,
);
```

**Image Display:**
- **Thumbnail**: 50x50 in list view
- **Preview**: 200x150 in claim details
- **Full-screen**: Interactive viewer with zoom

### Calculations

**Pending Amount Formula:**
```dart
pendingAmount = totalBills - totalAdvances - totalSettlements
```

**Example:**
- Bills: $500 (X-Ray: $200, Medications: $150, Room: $150)
- Advances: $100
- Settlements: $200
- **Pending**: $500 - $100 - $200 = **$200**

### Navigation

**Route Configuration:**
```dart
routes: {
  '/': DashboardScreen
  '/create-claim': EnhancedCreateClaimScreen
  '/claim-detail': ClaimDetailScreen
  '/bills': BillsScreen
  '/advances': AdvancesScreen
  '/settlements': SettlementsScreen
  '/settings': SettingsScreen
}
```

**Bottom Navigation:**
- Dashboard (index 0)
- Bills (index 1)
- Advances (index 2)
- Settlements (index 3)
- Settings (index 4)

---

## 📸 Screenshots

### Dashboard
```
┌─────────────────────────────────┐
│ Insurance Claim Management   🔔 │
├─────────────────────────────────┤
│ Welcome, ANAND! 👤              │
├─────────────────────────────────┤
│ ┌──┐ ┌──┐ ┌──┐ ┌──┐            │
│ │2 │ │1 │ │3 │ │1 │            │
│ │Dr│ │Su│ │Ap│ │Re│            │
│ └──┘ └──┘ └──┘ └──┘            │
├─────────────────────────────────┤
│ Pending Amount: $1,500          │
├─────────────────────────────────┤
│ [Pending][Approved][All Claims] │
├─────────────────────────────────┤
│ 📋 Claim #12345                 │
│ 🏥 Apollo Hospital              │
│ Status: Submitted 🟣            │
│ Total: $500 [View Details]      │
└─────────────────────────────────┘
```

### Create Claim with Image Upload
```
┌─────────────────────────────────┐
│ New Claim                    ✕  │
├─────────────────────────────────┤
│ [Save Draft] [Submit Claim]     │
├─────────────────────────────────┤
│ Hospital: Apollo Hospital ▼     │
│ Patient: John Doe              │
│ Date: 02/06/2026 📅            │
├─────────────────────────────────┤
│ Bills & Advances                │
│ ┌─────────────────────────┐     │
│ │ [Image] X-Ray    $200   │⋮   │
│ │ 📅 02/01/26             │     │
│ │ 📷 Image attached       │     │
│ └─────────────────────────┘     │
│ [+ Add Bill Item]               │
├─────────────────────────────────┤
│ Advance Paid: $100 →            │
│ Settlement: $0 →                │
│ Pending Amount: $100 🔴         │
└─────────────────────────────────┘
```

### Rejection Dialog
```
┌─────────────────────────────────┐
│ ❌ Reject Claim                 │
├─────────────────────────────────┤
│ Select rejection reason:        │
│                                  │
│ ○ Incomplete documentation      │
│ ○ Bill exceeds policy limit     │
│ ○ Treatment not covered         │
│ ○ Duplicate claim               │
│ ○ Invalid hospital              │
│ ● Other                         │
│   ┌───────────────────────┐     │
│   │ Custom reason...      │     │
│   └───────────────────────┘     │
│                                  │
│ [Cancel] [Reject Claim]         │
└─────────────────────────────────┘
```

---

## 🎨 Design System

### Colors
```dart
Primary: #2196F3 (Blue)
Draft: #2A329F (Deep Blue)
Submitted: #50036B (Purple)
Approved: #076D4B (Green)
Rejected: #DA0C1E (Red)
Settled: #FF9800 (Orange)
Background: #F5F5F5 (Light Gray)
```

### Typography
```dart
H1: 32px, Bold
H2: 28px, Bold
H3: 24px, Semi-bold
H4: 20px, Semi-bold
Body Large: 16px, Regular
Body Medium: 14px, Regular
Body Small: 12px, Regular
```

---

## 🚧 Future Enhancements

### Planned Features
- [ ] **Cloud Sync**: Firebase integration for multi-device sync
- [ ] **PDF Export**: Generate PDF reports of claims
- [ ] **Email Integration**: Send claims via email
- [ ] **OCR**: Auto-extract data from bill images
- [ ] **Analytics Dashboard**: Charts and insights
- [ ] **Push Notifications**: Real-time status updates
- [ ] **Multi-language**: Support for regional languages
- [ ] **Dark Mode**: Theme switching
- [ ] **Offline Mode**: Work without internet
- [ ] **Payment Gateway**: In-app payment processing

### Technical Improvements
- [ ] Unit tests (80%+ coverage)
- [ ] Integration tests
- [ ] CI/CD pipeline
- [ ] Error logging (Sentry/Firebase)
- [ ] Performance monitoring
- [ ] Code documentation
- [ ] API integration

---

## 🐛 Troubleshooting

### Common Issues

**1. Images not displaying**
```
Problem: Bill images show broken icon
Solution:
- Check file permissions
- Verify image path exists
- Check File.existsSync()
```

**2. State not updating**
```
Problem: UI doesn't reflect changes
Solution:
- Ensure notifyListeners() is called
- Verify Consumer widget wraps UI
- Check Provider is in widget tree
```

**3. Image upload fails**
```
Problem: Camera/gallery not opening
Solution:
- Check platform permissions
- Verify Info.plist (iOS)
- Check AndroidManifest.xml (Android)
```

---

## 📝 License

This project is licensed under the MIT License.

---

## 👨‍💻 Author

**Your Name**
- Name : Anand Ranjan
- GitHub: [23BCS](https://github.com/23BCS)

---

## 🙏 Acknowledgments

- Flutter Team
- Provider Package Contributors
- Image Picker Plugin Developers
- Open Source Community

---

**Built with ❤️ using Flutter**

**Version:** 1.0.0  
**Last Updated:** February 2026
