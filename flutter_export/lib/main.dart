import 'package:flutter/material.dart';
import 'theme.dart';
import 'widgets/phone_frame.dart';
import 'screens/dashboard_screen.dart';
import 'screens/bills_screen.dart';
import 'screens/insights_screen.dart';
import 'screens/settings_screen.dart';
import 'screens/onboarding.dart';

void main() => runApp(const BillrApp());

class BillrApp extends StatelessWidget {
  const BillrApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Billr',
      debugShowCheckedModeBanner: false,
      theme: buildAppTheme(),
      // For real app use: home: const DashboardScreen(),
      home: const GalleryScreen(),
    );
  }
}

/// Demo gallery showing all screens. Replace with `DashboardScreen()` to ship.
class GalleryScreen extends StatelessWidget {
  const GalleryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final screens = [
      ('DASHBOARD', const DashboardScreen()),
      ('BILLS', const BillsScreen()),
      ('INSIGHTS', const InsightsScreen()),
      ('SETTINGS', const SettingsScreen()),
      ('WELCOME', const WelcomeScreen()),
      ('TOUR 1', const Tour1()),
      ('TOUR 2', const Tour2()),
      ('TOUR 3', const Tour3()),
      ('NAME', const NameScreen()),
      ('INCOME', const IncomeScreen()),
      ('FIRST BILL', const AddBillScreen()),
      ('NOTIFICATIONS', const NotificationsScreen()),
      ('ALL SET', const AllSetScreen()),
    ];

    return Scaffold(
      backgroundColor: const Color(0xFF07070C),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(vertical: 48, horizontal: 32),
        child: Center(
          child: Wrap(
            spacing: 40, runSpacing: 40, alignment: WrapAlignment.center,
            children: screens.map((s) => PhoneFrame(label: s.$1, child: s.$2)).toList(),
          ),
        ),
      ),
    );
  }
}
