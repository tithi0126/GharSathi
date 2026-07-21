import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'theme/app_theme.dart';
import 'screens/splash_screen.dart';
import 'screens/login_screen.dart';
import 'screens/dashboard_screen.dart';
import 'screens/booking_flow.dart';
import 'screens/booking_status_screen.dart';
import 'screens/professional_profile_screen.dart';
import 'screens/booking_success_screen.dart';

void main() {
  runApp(const GharSathiApp());
}

class GharSathiApp extends StatelessWidget {
  const GharSathiApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Ghar Sathi',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      initialRoute: '/',
      routes: {
        '/': (context) => const SplashScreen(),
        '/login': (context) => const LoginScreen(),
        '/dashboard': (context) => const DashboardScreen(),
      },
      // Using onGenerateRoute for more complex navigation like booking flow
      onGenerateRoute: (settings) {
        if (settings.name == '/booking-flow') {
          final services = settings.arguments as List<Map<String, dynamic>>;
          return MaterialPageRoute(
            builder: (context) => BookingFlow(services: services),
          );
        }
        if (settings.name == '/booking-status') {
          final bookingId = settings.arguments as String;
          return MaterialPageRoute(
            builder: (context) => BookingStatusScreen(bookingId: bookingId),
          );
        }
        if (settings.name == '/professional-profile') {
          final worker = settings.arguments as Map<String, String>;
          return MaterialPageRoute(
            builder: (context) => ProfessionalProfileScreen(worker: worker),
          );
        }
        if (settings.name == '/booking-success') {
          final total = settings.arguments as double;
          return MaterialPageRoute(
            builder: (context) => BookingSuccessScreen(total: total),
          );
        }
        return null;
      },
    );
  }
}
