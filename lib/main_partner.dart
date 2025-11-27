import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'features/auth/partner_login_screen.dart';
import 'features/auth/partner_register_screen.dart';
import 'features/dashboard/partner_dashboard_screen.dart';
import 'features/dashboard/partner_requests_screen.dart';


void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(); // Uncomment when firebase options are generated
  runApp(const PartnerApp());
}

class PartnerApp extends StatelessWidget {
  const PartnerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Pitchain Partner',
      theme: ThemeData(
        primarySwatch: Colors.orange,
        useMaterial3: true,
      ),
      initialRoute: '/partner-login',
      routes: {
        '/partner-login': (context) => const PartnerLoginScreen(),
        '/partner-register': (context) => const PartnerRegisterScreen(),
        '/partner-dashboard': (context) => const PartnerDashboardScreen(),
        '/partner-requests': (context) => const PartnerRequestsScreen(),
      },
    );
  }
}
