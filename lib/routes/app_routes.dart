import 'package:flutter/material.dart';
import '../screens/splashScreen/splash_screen.dart';
import '../screens/onboarding/onboarding_screen.dart';
import '../dashboard/dashboard_screen.dart';
import '../screens/claim/create_claim_screen.dart';
import '../screens/claim/claim_detail_screen.dart';
import '../screens/bills/bills_screen.dart';
import '../screens/advances/advances_screen.dart';
import '../screens/settlements/settlement_screen.dart';
import '../screens/settings/settings_screen.dart';

class AppRoutes {
  static const String splash = '/';
  static const String onboarding = '/onboarding';
  static const String dashboard = '/dashboard';
  static const String createClaim = '/create-claim';
  static const String claimDetail = '/claim-detail';
  static const String bills = '/bills';
  static const String advances = '/advances';
  static const String settlements = '/settlements';
  static const String settings = '/settings';

  static Route<dynamic> generateRoute(RouteSettings routeSettings) {
    switch (routeSettings.name) {
      case splash:
        return MaterialPageRoute(builder: (_) => const SplashScreen());
      
      case onboarding:
        return MaterialPageRoute(builder: (_) => const OnBoardingScreen());
      
      case dashboard:
        return MaterialPageRoute(builder: (_) => const DashboardScreen());
      
      case createClaim:
        final claimId = routeSettings.arguments as String?;
        return MaterialPageRoute(
          builder: (_) => EnhancedCreateClaimScreen(claimId: claimId),
        );
      
      case claimDetail:
        final claimId = routeSettings.arguments as String;
        return MaterialPageRoute(
          builder: (_) => ClaimDetailScreen(claimId: claimId),
        );
      
      case bills:
        return MaterialPageRoute(builder: (_) => const BillsScreen());
      
      case advances:
        return MaterialPageRoute(builder: (_) => const AdvancesScreen());
      
      case settlements:
        return MaterialPageRoute(builder: (_) => const SettlementsScreen());
      
      case settings:
        return MaterialPageRoute(builder: (_) => const SettingsScreen());

      default:
        return MaterialPageRoute(
          builder: (_) => Scaffold(
            body: Center(
              child: Text('No route defined for ${routeSettings.name}'),
            ),
          ),
        );
    }
  }
}