import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../services/api_client.dart';
import '../../services/auth_store.dart';
import '../attendance/attendance_screen.dart';
import '../customers/customers_screen.dart';
import '../dashboard/dashboard_screen.dart';
import '../hr/expense_screen.dart';
import '../hr/leave_screen.dart';
import '../invoices/invoices_screen.dart';
import '../notices/notices_screen.dart';
import '../products/products_screen.dart';

class MainLayout extends StatefulWidget {
  const MainLayout({super.key});

  @override
  State<MainLayout> createState() => _MainLayoutState();
}

class _MainLayoutState extends State<MainLayout> {
  int _currentIndex = 0;
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  final List<Widget> _screens = [
    const DashboardScreen(),
    const InvoicesScreen(),
    const ProductsScreen(),
    const CustomersScreen(),
  ];

  final List<String> _titles = [
    'Dashboard',
    'Invoices',
    'Inventory',
    'Customers',
  ];

  void _onItemTapped(int index) {
    setState(() {
      _currentIndex = index;
    });
  }

  Future<void> _logout(BuildContext context) async {
    final api = context.read<ApiClient>();
    final auth = context.read<AuthStore>();
    try {
      await api.logout();
    } catch (_) {
      // ignore
    } finally {
      await auth.logout();
      if (mounted) {
        Navigator.of(context).pushReplacementNamed('/');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    // User data usage temporarily removed until AuthStore is updated
    
    return Scaffold(
      key: _scaffoldKey,
      appBar: AppBar(
        title: Text(
          _titles[_currentIndex],
          style: const TextStyle(fontWeight: FontWeight.w800, letterSpacing: -0.5),
        ),
        centerTitle: false,
        elevation: 0,
        backgroundColor: Colors.white,
        foregroundColor: const Color(0xFF0F172A), // Slate 900
        leading: IconButton(
          icon: const Icon(Icons.menu_rounded),
          onPressed: () => _scaffoldKey.currentState?.openDrawer(),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_none_rounded),
            onPressed: () => Navigator.of(context).pushNamed('/notices'),
          ),
          const SizedBox(width: 8),
        ],
      ),
      drawer: _buildDrawer(context),
      body: IndexedStack(
        index: _currentIndex,
        children: _screens,
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 20,
              offset: const Offset(0, -5),
            ),
          ],
        ),
        child: NavigationBar(
          selectedIndex: _currentIndex,
          onDestinationSelected: _onItemTapped,
          backgroundColor: Colors.white,
          indicatorColor: Colors.indigo.shade50,
          elevation: 0,
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.grid_view_rounded),
              selectedIcon: Icon(Icons.grid_view_rounded, color: Colors.indigo),
              label: 'Home',
            ),
            NavigationDestination(
              icon: Icon(Icons.receipt_long_rounded),
              selectedIcon: Icon(Icons.receipt_long_rounded, color: Colors.indigo),
              label: 'Invoices',
            ),
            NavigationDestination(
              icon: Icon(Icons.inventory_2_rounded),
              selectedIcon: Icon(Icons.inventory_2_rounded, color: Colors.indigo),
              label: 'Stock',
            ),
            NavigationDestination(
              icon: Icon(Icons.people_rounded),
              selectedIcon: Icon(Icons.people_rounded, color: Colors.indigo),
              label: 'Partners',
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDrawer(BuildContext context) {
    return Drawer(
      backgroundColor: Colors.white,
      surfaceTintColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.only(topRight: Radius.circular(20), bottomRight: Radius.circular(20)),
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.fromLTRB(24, 60, 24, 24),
            decoration: BoxDecoration(
              color: Colors.indigo.shade600,
            ),
            child: Row(
              children: [
                Container(
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Center(
                    child: Icon(Icons.storefront_rounded, color: Colors.white, size: 28),
                  ),
                ),
                const SizedBox(width: 16),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Vyapariq',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          letterSpacing: -0.5,
                        ),
                      ),
                      Text(
                        'Business Admin',
                        style: TextStyle(
                          color: Colors.white70,
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
              children: [
                _drawerItem(
                  context,
                  icon: Icons.dashboard_rounded,
                  label: 'Dashboard',
                  onTap: () {
                    Navigator.pop(context);
                    _onItemTapped(0);
                  },
                  isSelected: _currentIndex == 0,
                ),
                _drawerItem(
                  context,
                  icon: Icons.receipt_long_rounded,
                  label: 'Invoices & Billing',
                  onTap: () {
                    Navigator.pop(context);
                    _onItemTapped(1);
                  },
                  isSelected: _currentIndex == 1,
                ),
                _drawerItem(
                  context,
                  icon: Icons.inventory_2_rounded,
                  label: 'Product Catalog',
                  onTap: () {
                    Navigator.pop(context);
                    _onItemTapped(2);
                  },
                  isSelected: _currentIndex == 2,
                ),
                _drawerItem(
                  context,
                  icon: Icons.people_outline_rounded,
                  label: 'Customers',
                  onTap: () {
                    Navigator.pop(context);
                    _onItemTapped(3);
                  },
                  isSelected: _currentIndex == 3,
                ),
                const Divider(height: 32, color: Color(0xFFF1F5F9)), // Slate 100
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: Text(
                    'MANAGEMENT',
                    style: TextStyle(
                      color: Color(0xFF94A3B8), // Slate 400
                      fontSize: 10,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 1.2,
                    ),
                  ),
                ),
                _drawerItem(
                  context,
                  icon: Icons.fingerprint_rounded,
                  label: 'Attendance',
                  onTap: () {
                    Navigator.pop(context);
                    Navigator.pushNamed(context, '/attendance');
                  },
                ),
                _drawerItem(
                  context,
                  icon: Icons.calendar_today_rounded,
                  label: 'Leave Requests',
                  onTap: () {
                    Navigator.pop(context);
                    Navigator.pushNamed(context, '/hr/leaves');
                  },
                ),
                _drawerItem(
                  context,
                  icon: Icons.request_quote_rounded,
                  label: 'Expense Claims',
                  onTap: () {
                    Navigator.pop(context);
                    Navigator.pushNamed(context, '/hr/expenses');
                  },
                ),
                _drawerItem(
                  context,
                  icon: Icons.notifications_none_rounded,
                  label: 'Notices & Circulars',
                  onTap: () {
                    Navigator.pop(context);
                    Navigator.pushNamed(context, '/notices');
                  },
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: InkWell(
              onTap: () => _logout(context),
              borderRadius: BorderRadius.circular(12),
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF1F2), // Rose 50
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFFFFE4E6)), // Rose 100
                ),
                child: Row(
                  children: [
                    const Icon(Icons.logout_rounded, color: Color(0xFFE11D48)), // Rose 600
                    const SizedBox(width: 12),
                    const Text(
                      'Sign Out',
                      style: TextStyle(
                        color: Color(0xFFBE123C), // Rose 700
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _drawerItem(
    BuildContext context, {
    required IconData icon,
    required String label,
    required VoidCallback onTap,
    bool isSelected = false,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 4),
      child: ListTile(
        onTap: onTap,
        selected: isSelected,
        selectedTileColor: Colors.indigo.shade50,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        leading: Icon(
          icon,
          color: isSelected ? Colors.indigo.shade600 : const Color(0xFF64748B), // Slate 500
          size: 22,
        ),
        title: Text(
          label,
          style: TextStyle(
            color: isSelected ? Colors.indigo.shade700 : const Color(0xFF334155), // Slate 700
            fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
            fontSize: 14,
          ),
        ),
      ),
    );
  }
}
