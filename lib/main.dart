import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'features/attendance/attendance_screen.dart';
import 'features/auth/login_screen.dart';
import 'features/customers/customers_screen.dart';
import 'features/dashboard/dashboard_screen.dart';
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
            theme: ThemeData(
              colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
              useMaterial3: true,
            ),
            routes: {
              '/': (_) => a.isAuthenticated
                  ? const DashboardScreen()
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
