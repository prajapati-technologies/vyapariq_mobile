import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../services/api_client.dart';

class AttendanceScreen extends StatefulWidget {
  const AttendanceScreen({super.key});

  @override
  State<AttendanceScreen> createState() => _AttendanceScreenState();
}

class _AttendanceScreenState extends State<AttendanceScreen> {
  final _employeeId = TextEditingController();
  final _lat = TextEditingController(text: '0');
  final _lng = TextEditingController(text: '0');
  final _photoPath = TextEditingController(text: 'dummy.jpg');

  String? _result;
  String? _error;
  bool _loading = false;

  @override
  void dispose() {
    _employeeId.dispose();
    _lat.dispose();
    _lng.dispose();
    _photoPath.dispose();
    super.dispose();
  }

  Future<void> _call(String endpoint) async {
    setState(() {
      _loading = true;
      _error = null;
      _result = null;
    });
    try {
      final api = context.read<ApiClient>();
      final res = await api.postJson(endpoint, body: {
        'employee_id': int.tryParse(_employeeId.text.trim()),
        'latitude': double.tryParse(_lat.text.trim()),
        'longitude': double.tryParse(_lng.text.trim()),
        'photo_path': _photoPath.text.trim(),
      });
      setState(() => _result = res.toString());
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
      appBar: AppBar(title: const Text('Attendance')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextField(
              controller: _employeeId,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Employee ID'),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _lat,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    decoration: const InputDecoration(labelText: 'Latitude'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: TextField(
                    controller: _lng,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    decoration: const InputDecoration(labelText: 'Longitude'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _photoPath,
              decoration: const InputDecoration(labelText: 'Photo path (temporary)'),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: FilledButton(
                    onPressed: _loading ? null : () => _call('/api/attendance/check-in'),
                    child: const Text('Check-in'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: OutlinedButton(
                    onPressed: _loading ? null : () => _call('/api/attendance/check-out'),
                    child: const Text('Check-out'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            if (_loading) const Center(child: CircularProgressIndicator()),
            if (_error != null) ...[
              const SizedBox(height: 12),
              Text(_error!, style: TextStyle(color: Theme.of(context).colorScheme.error)),
            ],
            if (_result != null) ...[
              const SizedBox(height: 12),
              Text('Response:', style: const TextStyle(fontWeight: FontWeight.w600)),
              const SizedBox(height: 6),
              SelectableText(_result!),
            ],
            const SizedBox(height: 16),
            const Text(
              'Note: Abhi GPS/camera integrate nahi kiya. Next step me location + image capture add kar denge.',
              style: TextStyle(fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }
}

