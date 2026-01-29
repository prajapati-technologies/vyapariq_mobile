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
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        FilledButton.icon(
                          onPressed: () => Navigator.of(context).pushNamed('/attendance'),
                          icon: const Icon(Icons.fingerprint),
                          label: const Text('Attendance'),
                        ),
                        FilledButton.icon(
                          onPressed: () => Navigator.of(context).pushNamed('/products'),
                          icon: const Icon(Icons.inventory_2),
                          label: const Text('Products'),
                        ),
                        FilledButton.icon(
                          onPressed: () => Navigator.of(context).pushNamed('/customers'),
                          icon: const Icon(Icons.people),
                          label: const Text('Customers'),
                        ),
                        FilledButton.icon(
                          onPressed: () => Navigator.of(context).pushNamed('/invoices'),
                          icon: const Icon(Icons.receipt_long),
                          label: const Text('Invoices'),
                        ),
                        FilledButton.icon(
                          onPressed: () => Navigator.of(context).pushNamed('/notices'),
                          icon: const Icon(Icons.campaign),
                          label: const Text('Notices'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
      ),
    );
  }

  Widget _kv(String k, Object? v) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        children: [
          Expanded(child: Text(k)),
          Text(v?.toString() ?? '-', style: const TextStyle(fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}

