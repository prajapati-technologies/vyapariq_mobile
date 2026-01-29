import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'hr_service.dart';
import '../../services/api_client.dart';
import '../../services/auth_store.dart';

class ExpenseScreen extends StatefulWidget {
  const ExpenseScreen({super.key});

  @override
  State<ExpenseScreen> createState() => _ExpenseScreenState();
}

class _ExpenseScreenState extends State<ExpenseScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  late HrService _hrService;
  List<dynamic> _expenses = [];
  bool _isLoading = false;

  final _formKey = GlobalKey<FormState>();
  String _title = '';
  String _amount = '';

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    final auth = Provider.of<AuthStore>(context, listen: false);
    _hrService = HrService(ApiClient(auth: auth));
    _fetchExpenses();
  }

  Future<void> _fetchExpenses() async {
    setState(() => _isLoading = true);
    try {
      final expenses = await _hrService.getExpenses();
      setState(() => _expenses = expenses);
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error: $e')));
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _submitExpense() async {
    if (!_formKey.currentState!.validate()) return;
    _formKey.currentState!.save();

    setState(() => _isLoading = true);
    try {
      await _hrService.submitExpense({
        'title': _title,
        'amount': _amount,
        // TODO: specific proof_image_path upload logic
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Expense submitted successfully!')),
      );
      _fetchExpenses();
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
        title: const Text('My Expenses'),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'History'),
            Tab(text: 'New Claim'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [_buildExpenseList(), _buildExpenseForm()],
      ),
    );
  }

  Widget _buildExpenseList() {
    if (_isLoading) return const Center(child: CircularProgressIndicator());
    if (_expenses.isEmpty)
      return const Center(child: Text('No expense claims found.'));

    return ListView.builder(
      itemCount: _expenses.length,
      itemBuilder: (context, index) {
        final expense = _expenses[index];
        return Card(
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: ListTile(
            title: Text(expense['title'] ?? 'Expense'),
            subtitle: Text(
              'Amount: ₹${expense['amount']}\nStatus: ${expense['status']}',
            ),
            trailing: Icon(
              expense['status'] == 'approved'
                  ? Icons.check_circle
                  : Icons.hourglass_empty,
              color: expense['status'] == 'approved'
                  ? Colors.green
                  : Colors.orange,
            ),
          ),
        );
      },
    );
  }

  Widget _buildExpenseForm() {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Form(
        key: _formKey,
        child: ListView(
          children: [
            TextFormField(
              decoration: const InputDecoration(labelText: 'Expense Title'),
              validator: (v) => v!.isEmpty ? 'Required' : null,
              onSaved: (v) => _title = v!,
            ),
            const SizedBox(height: 16),
            TextFormField(
              decoration: const InputDecoration(labelText: 'Amount (₹)'),
              keyboardType: TextInputType.number,
              validator: (v) => v!.isEmpty ? 'Required' : null,
              onSaved: (v) => _amount = v!,
            ),
            const SizedBox(height: 16),
            // Placeholder for image upload
            Container(
              height: 150,
              color: Colors.grey.shade200,
              child: const Center(
                child: Text('Tap to upload proof (Coming Soon)'),
              ),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: _isLoading ? null : _submitExpense,
              child: const Text('Submit Claim'),
            ),
          ],
        ),
      ),
    );
  }
}
