import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';

import 'features/attendance/attendance_screen.dart';
import 'features/auth/login_screen.dart';
import 'features/customers/customers_screen.dart';
import 'features/dashboard/dashboard_screen.dart';
import 'features/home/main_layout.dart';
import 'features/invoices/invoices_screen.dart';
import 'features/notices/notices_screen.dart';
import 'features/products/products_screen.dart';
import 'features/hr/leave_screen.dart';
import 'features/hr/expense_screen.dart';
import 'services/api_client.dart';
import 'services/auth_store.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final auth = AuthStore();
  await auth.loadFromStorage();
  runApp(EkBillApp(auth: auth));
}

class EkBillApp extends StatelessWidget {
  const EkBillApp({super.key, required this.auth});

  final AuthStore auth;

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider<AuthStore>.value(value: auth),
        ProxyProvider<AuthStore, ApiClient>(
          update: (context, a, previous) => ApiClient(auth: a),
        ),
      ],
      child: Consumer<AuthStore>(
        builder: (context, a, child) {
          return MaterialApp(
            title: 'EkBill',
            debugShowCheckedModeBanner: false,
            theme: ThemeData(
              colorScheme: ColorScheme.fromSeed(
                seedColor: const Color(0xFF4F46E5), // Indigo 600
                primary: const Color(0xFF4F46E5),
                surface: const Color(0xFFF8FAFC), // Slate 50
                surfaceContainer: Colors.white,
              ),
              scaffoldBackgroundColor: const Color(0xFFF8FAFC), // Slate 50
              useMaterial3: true,
              fontFamily: GoogleFonts.outfit().fontFamily,
              appBarTheme: const AppBarTheme(
                backgroundColor: Colors.white,
                surfaceTintColor: Colors.transparent,
                elevation: 0,
                iconTheme: IconThemeData(color: Color(0xFF0F172A)), // Slate 900
                titleTextStyle: TextStyle(
                  color: Color(0xFF0F172A),
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              // cardTheme removed to avoid version mismatch
              inputDecorationTheme: InputDecorationTheme(
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: Color(0xFFCBD5E1)), // Slate 300
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: Color(0xFFE2E8F0)), // Slate 200
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: Color(0xFF4F46E5), width: 2),
                ),
              ),
            ),
            routes: {
              '/': (_) => a.isAuthenticated
                  ? const MainLayout()
                  : const LoginScreen(),
              '/attendance': (_) => const AttendanceScreen(),
              '/products': (_) => const ProductsScreen(),
              '/customers': (_) => const CustomersScreen(),
              '/invoices': (_) => const InvoicesScreen(),
              '/notices': (_) => const NoticesScreen(),
              '/hr/leaves': (_) => const LeaveScreen(),
              '/hr/expenses': (_) => const ExpenseScreen(),
            },
          );
        },
      ),
    );
  }
}
