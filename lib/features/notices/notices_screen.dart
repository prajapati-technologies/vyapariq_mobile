import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../services/api_client.dart';

class NoticesScreen extends StatefulWidget {
  const NoticesScreen({super.key});

  @override
  State<NoticesScreen> createState() => _NoticesScreenState();
}

class _NoticesScreenState extends State<NoticesScreen> {
  bool _loading = true;
  String? _error;
  List<dynamic> _unread = const [];
  List<dynamic> _mandatory = const [];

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
      final unreadRes = await api.getJson('/api/notices-unread');
      final mandatoryRes = await api.getJson('/api/notices-mandatory');
      setState(() {
        _unread = (unreadRes['data'] as List<dynamic>? ?? const []);
        _mandatory = (mandatoryRes['data'] as List<dynamic>? ?? const []);
      });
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
      appBar: AppBar(title: const Text('Notices')),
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
                    const Text('Unread', style: TextStyle(fontWeight: FontWeight.w600)),
                    const SizedBox(height: 8),
                    if (_unread.isEmpty) const Text('No unread notices.'),
                    for (final n in _unread) _noticeCard(n),
                    const SizedBox(height: 16),
                    const Text('Mandatory (High/Urgent)', style: TextStyle(fontWeight: FontWeight.w600)),
                    const SizedBox(height: 8),
                    if (_mandatory.isEmpty) const Text('No mandatory notices.'),
                    for (final n in _mandatory) _noticeCard(n),
                  ],
                ),
              ),
      ),
    );
  }

  Widget _noticeCard(dynamic n) {
    final m = (n is Map<String, dynamic>) ? n : <String, dynamic>{};
    return Card(
      child: ListTile(
        title: Text(m['title']?.toString() ?? 'Notice'),
        subtitle: Text(m['content']?.toString() ?? ''),
      ),
    );
  }
}

