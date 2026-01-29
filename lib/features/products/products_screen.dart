import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../services/api_client.dart';

class ProductsScreen extends StatefulWidget {
  const ProductsScreen({super.key});

  @override
  State<ProductsScreen> createState() => _ProductsScreenState();
}

class _ProductsScreenState extends State<ProductsScreen> {
  final _search = TextEditingController();
  bool _loading = true;
  String? _error;
  List<dynamic> _items = const [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final api = context.read<ApiClient>();
      final res = await api.getJson('/api/products');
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

  Future<void> _doSearch() async {
    final q = _search.text.trim();
    if (q.isEmpty) return _load();

    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final api = context.read<ApiClient>();
      final res = await api.getJson('/api/products/search?q=${Uri.encodeQueryComponent(q)}');
      final list = (res['data'] as List<dynamic>? ?? const []);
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
      appBar: AppBar(title: const Text('Products')),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _search,
                      decoration: const InputDecoration(
                        labelText: 'Search (name/HSN)',
                        border: OutlineInputBorder(),
                        isDense: true,
                      ),
                      onSubmitted: (_) => _doSearch(),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton(
                    tooltip: 'Search',
                    onPressed: _loading ? null : _doSearch,
                    icon: const Icon(Icons.search),
                  ),
                ],
              ),
            ),
            Expanded(
              child: _loading
                  ? const Center(child: CircularProgressIndicator())
                  : RefreshIndicator(
                      onRefresh: _load,
                      child: ListView.builder(
                        itemCount: _items.length + (_error != null ? 1 : 0),
                        itemBuilder: (context, i) {
                          if (_error != null && i == 0) {
                            return Padding(
                              padding: const EdgeInsets.all(12),
                              child: Text(_error!, style: TextStyle(color: Theme.of(context).colorScheme.error)),
                            );
                          }
                          final idx = _error != null ? i - 1 : i;
                          final p = _items[idx] as Map<String, dynamic>;
                          final name = p['name']?.toString() ?? 'Unnamed';
                          final stock = p['current_stock']?.toString() ?? '-';
                          final price = p['selling_price']?.toString() ?? p['price']?.toString() ?? '-';
                          return ListTile(
                            title: Text(name),
                            subtitle: Text('Stock: $stock'),
                            trailing: Text('₹$price'),
                          );
                        },
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

