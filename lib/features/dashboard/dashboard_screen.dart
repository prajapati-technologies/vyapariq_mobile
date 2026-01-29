import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../services/api_client.dart';
import '../../services/auth_store.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  Map<String, dynamic>? _data;
  String? _error;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final api = context.read<ApiClient>();
      final res = await api.getJson('/api/dashboard');
      setState(() => _data = res['data'] as Map<String, dynamic>?);
    } on ApiException catch (e) {
      setState(() => _error = e.message);
    } catch (e) {
      setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.read<AuthStore>();
    final api = context.read<ApiClient>();
    final stats = (_data?['stats'] is Map<String, dynamic>) ? (_data!['stats'] as Map<String, dynamic>) : null;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Dashboard'),
        actions: [
          IconButton(
            tooltip: 'Logout',
            onPressed: () async {
              await api.logout();
              await auth.logout();
            },
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      body: SafeArea(
        child: _loading
            ? const Center(child: CircularProgressIndicator())
            : RefreshIndicator(
                onRefresh: _load,
                child: ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    if (_error != null) ...[
                      Text(_error!, style: TextStyle(color: Theme.of(context).colorScheme.error)),
                      const SizedBox(height: 12),
                    ],
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('Quick Stats', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                            const SizedBox(height: 8),
                            _kv('Today Sales', stats?['today_sales']),
                            _kv('Month Sales', stats?['month_sales']),
                            _kv('Today Invoices', stats?['today_invoices']),
                            _kv('Low Stock Alerts', stats?['low_stock_alerts']),
                            _kv('Expiry Alerts', stats?['expiry_alerts']),
                            _kv('Pending Credit', stats?['pending_credit']),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    
                    if (_data?['hr_stats'] != null) ...[
                      const Text('HR Overview', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Expanded(
                            child: _statCard(
                              context,
                              'Employees',
                              _data!['hr_stats']['total_employees']?.toString() ?? '0',
                              Icons.groups_rounded,
                              Colors.blue,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _statCard(
                              context,
                              'Leave Req.',
                              _data!['hr_stats']['pending_leaves']?.toString() ?? '0',
                              Icons.calendar_month_rounded,
                              Colors.orange,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),
                    ],

                    const Text('Recent Invoices', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    if (_data?['recent_invoices'] != null && (_data!['recent_invoices'] as List).isNotEmpty)
                      ...(_data!['recent_invoices'] as List).map((inv) {
                        return Card(
                          margin: const EdgeInsets.only(bottom: 8),
                          child: ListTile(
                            leading: CircleAvatar(
                              backgroundColor: Colors.indigo.shade50,
                              child: const Icon(Icons.receipt_long, color: Colors.indigo, size: 20),
                            ),
                            title: Text(inv['invoice_no']?.toString() ?? 'INV#', style: const TextStyle(fontWeight: FontWeight.bold)),
                            subtitle: Text(inv['customer']?['name']?.toString() ?? 'Walk-in Customer'),
                            trailing: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text('₹${inv['total_amount']}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                                Text(
                                  inv['payment_status']?.toString() ?? '-',
                                  style: TextStyle(
                                    fontSize: 10,
                                    color: (inv['payment_status'] == 'PAID') ? Colors.green : Colors.red,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      }),
                    if (_data?['recent_invoices'] == null || (_data!['recent_invoices'] as List).isEmpty)
                       const Center(child: Padding(
                         padding: EdgeInsets.all(16),
                         child: Text('No recent invoices', style: TextStyle(color: Colors.grey)),
                       )),

                    const SizedBox(height: 24),
                  ],
                ),
              ),
      ),
    );
  }

  Widget _statCard(BuildContext context, String title, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 28),
          const SizedBox(height: 12),
          Text(value, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800, color: Colors.black87)),
          Text(title, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Colors.grey.shade600)),
        ],
      ),
    );
  }

  Widget _kv(String k, Object? v) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(k, style: TextStyle(color: Colors.grey.shade600, fontSize: 13, fontWeight: FontWeight.w500)),
          Text(v?.toString() ?? '-', style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
        ],
      ),
    );
  }
}

