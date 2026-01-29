import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'hr_service.dart';
import '../../services/api_client.dart';
import '../../services/auth_store.dart';

class LeaveScreen extends StatefulWidget {
  const LeaveScreen({super.key});

  @override
  State<LeaveScreen> createState() => _LeaveScreenState();
}

class _LeaveScreenState extends State<LeaveScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  late HrService _hrService;
  List<dynamic> _leaves = [];
  bool _isLoading = false;

  final _formKey = GlobalKey<FormState>();
  String _leaveType = 'Casual';
  DateTime _startDate = DateTime.now();
  DateTime _endDate = DateTime.now();
  String _reason = '';

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    final auth = Provider.of<AuthStore>(context, listen: false);
    _hrService = HrService(ApiClient(auth: auth));
    _fetchLeaves();
  }

  Future<void> _fetchLeaves() async {
    setState(() => _isLoading = true);
    try {
      final leaves = await _hrService.getLeaves();
      setState(() => _leaves = leaves);
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error: $e')));
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _submitLeave() async {
    if (!_formKey.currentState!.validate()) return;
    _formKey.currentState!.save();

    setState(() => _isLoading = true);
    try {
      await _hrService.applyLeave({
        'leave_type': _leaveType,
        'start_date': _startDate.toIso8601String().split('T')[0],
        'end_date': _endDate.toIso8601String().split('T')[0],
        'reason': _reason,
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Leave applied successfully!')),
      );
      _fetchLeaves();
      _tabController.animateTo(0);
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Failed: $e')));
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Leave Management'),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'My Leaves'),
            Tab(text: 'Apply Leave'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [_buildLeaveList(), _buildApplyForm()],
      ),
    );
  }

  Widget _buildLeaveList() {
    if (_isLoading) return const Center(child: CircularProgressIndicator());
    if (_leaves.isEmpty)
      return const Center(child: Text('No leave history found.'));

    return ListView.builder(
      itemCount: _leaves.length,
      itemBuilder: (context, index) {
        final leave = _leaves[index];
        return Card(
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: ListTile(
            title: Text('${leave['leave_type']} Leave'),
            subtitle: Text(
              '${leave['start_date']} to ${leave['end_date']}\nReason: ${leave['reason']}',
            ),
            trailing: Chip(
              label: Text(leave['status'] ?? 'Pending'),
              backgroundColor: _getStatusColor(leave['status']),
            ),
          ),
        );
      },
    );
  }

  Widget _buildApplyForm() {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Form(
        key: _formKey,
        child: ListView(
          children: [
            DropdownButtonFormField<String>(
              value: _leaveType,
              decoration: const InputDecoration(labelText: 'Leave Type'),
              items: [
                'Casual',
                'Sick',
                'Earned',
                'Unpaid',
              ].map((t) => DropdownMenuItem(value: t, child: Text(t))).toList(),
              onChanged: (v) => setState(() => _leaveType = v!),
            ),
            const SizedBox(height: 16),
            ListTile(
              title: const Text('Start Date'),
              subtitle: Text("${_startDate.toLocal()}".split(' ')[0]),
              trailing: const Icon(Icons.calendar_today),
              onTap: () async {
                final d = await showDatePicker(
                  context: context,
                  initialDate: _startDate,
                  firstDate: DateTime(2020),
                  lastDate: DateTime(2030),
                );
                if (d != null) setState(() => _startDate = d);
              },
            ),
            ListTile(
              title: const Text('End Date'),
              subtitle: Text("${_endDate.toLocal()}".split(' ')[0]),
              trailing: const Icon(Icons.calendar_today),
              onTap: () async {
                final d = await showDatePicker(
                  context: context,
                  initialDate: _endDate,
                  firstDate: DateTime(2020),
                  lastDate: DateTime(2030),
                );
                if (d != null) setState(() => _endDate = d);
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              decoration: const InputDecoration(labelText: 'Reason'),
              maxLines: 3,
              validator: (v) => v!.isEmpty ? 'Please enter a reason' : null,
              onSaved: (v) => _reason = v!,
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: _isLoading ? null : _submitLeave,
              child: const Text('Submit Application'),
            ),
          ],
        ),
      ),
    );
  }

  Color _getStatusColor(String? status) {
    switch (status?.toLowerCase()) {
      case 'approved':
        return Colors.green.shade100;
      case 'rejected':
        return Colors.red.shade100;
      default:
        return Colors.orange.shade100;
    }
  }
}
