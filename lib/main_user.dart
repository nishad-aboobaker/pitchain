import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'features/auth/user_login_screen.dart';
import 'features/auth/user_register_screen.dart';
import 'features/home/workshop_list_screen.dart';
import 'features/workshop/workshop_details_screen.dart';
import 'features/bookings/create_booking_screen.dart';
import 'features/bookings/booking_tracking_screen.dart';
import 'firebase_options.dart';

await Firebase.initializeApp(
  options: DefaultFirebaseOptions.currentPlatform,
);

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
 await Firebase.initializeApp(); // Uncomment when firebase options are generated
  runApp(const UserApp());
}

class UserApp extends StatelessWidget {
  const UserApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Pitchain User',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        useMaterial3: true,
      ),
      initialRoute: '/user-login',
      routes: {
        '/user-login': (context) => const UserLoginScreen(),
        '/user-register': (context) => const UserRegisterScreen(),
        '/user-home': (context) => const WorkshopListScreen(),
        '/workshop-details': (context) => const WorkshopDetailsScreen(),
        '/create-booking': (context) => const CreateBookingScreen(),
        '/booking-tracking': (context) => const BookingTrackingScreen(),
      },
    );
  }
}
