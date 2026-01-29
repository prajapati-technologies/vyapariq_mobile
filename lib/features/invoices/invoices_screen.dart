import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../services/api_client.dart';
import 'invoice_detail_screen.dart';

class InvoicesScreen extends StatefulWidget {
  const InvoicesScreen({super.key});

  @override
  State<InvoicesScreen> createState() => _InvoicesScreenState();
}

class _InvoicesScreenState extends State<InvoicesScreen> {
  bool _loading = true;
  String? _error;
  List<dynamic> _items = const [];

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
      final res = await api.getJson('/api/invoices');
      final data = res['data'];
      final list = (data is Map<String, dynamic>) ? (data['data'] as List<dynamic>? ?? const []) : const [];
      setState(() => _items = list);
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
    return Scaffold(
      appBar: AppBar(title: const Text('Invoices')),
      body: SafeArea(
        child: _loading
            ? const Center(child: CircularProgressIndicator())
            : RefreshIndicator(
                onRefresh: _load,
                child: ListView.builder(
                  padding: const EdgeInsets.all(8),
                  itemCount: _items.length + (_error != null ? 1 : 0),
                  itemBuilder: (context, i) {
                    if (_error != null && i == 0) {
                      return Padding(
                        padding: const EdgeInsets.all(12),
                        child: Text(_error!, style: TextStyle(color: Theme.of(context).colorScheme.error)),
                      );
                    }
                    final idx = _error != null ? i - 1 : i;
                    final inv = _items[idx] as Map<String, dynamic>;
                    final id = inv['id']?.toString() ?? '';
                    final no = inv['invoice_no']?.toString() ?? 'Invoice';
                    final total = inv['total_amount']?.toString() ?? '-';
                    final status = inv['payment_status']?.toString() ?? '';
                    return Card(
                      child: ListTile(
                        title: Text(no),
                        subtitle: Text('₹$total • $status'),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(builder: (_) => InvoiceDetailScreen(invoiceId: id, invoiceNo: no)),
                          );
                        },
                      ),
                    );
                  },
                ),
              ),
      ),
    );
  }
}

