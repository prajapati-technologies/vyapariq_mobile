import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../services/api_client.dart';

class InvoiceDetailScreen extends StatefulWidget {
  const InvoiceDetailScreen({super.key, required this.invoiceId, required this.invoiceNo});

  final String invoiceId;
  final String invoiceNo;

  @override
  State<InvoiceDetailScreen> createState() => _InvoiceDetailScreenState();
}

class _InvoiceDetailScreenState extends State<InvoiceDetailScreen> {
  bool _loading = true;
  String? _error;
  Map<String, dynamic>? _invoice;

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
      final res = await api.getJson('/api/invoices/${widget.invoiceId}');
      setState(() => _invoice = res['data'] as Map<String, dynamic>?);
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
    final items = (_invoice?['items'] as List<dynamic>? ?? const []);
    final customer = (_invoice?['customer'] as Map<String, dynamic>?);

    return Scaffold(
      appBar: AppBar(title: Text(widget.invoiceNo)),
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
                            _kv('Customer', customer?['name']),
                            _kv('Total', _invoice?['total_amount']),
                            _kv('Status', _invoice?['payment_status']),
                            _kv('Date', _invoice?['invoice_date']),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    const Text('Items', style: TextStyle(fontWeight: FontWeight.w600)),
                    const SizedBox(height: 8),
                    for (final it in items)
                      Card(
                        child: ListTile(
                          title: Text(it['product']?['name']?.toString() ?? 'Item'),
                          subtitle: Text('Qty: ${it['qty'] ?? '-'} • Rate: ${it['rate'] ?? '-'}'),
                          trailing: Text('₹${it['total'] ?? '-'}'),
                        ),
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

