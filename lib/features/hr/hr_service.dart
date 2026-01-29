import '../../services/api_client.dart';

class HrService {
  HrService(this.api);

  final ApiClient api;

  Future<List<dynamic>> getLeaves() async {
    final res = await api.getJson('/api/leaves');
    return res['data'] ?? [];
  }

  Future<void> applyLeave(Map<String, dynamic> data) async {
    await api.postJson('/api/leaves', body: data);
  }

  Future<List<dynamic>> getExpenses() async {
    final res = await api.getJson('/api/expenses');
    return res['data'] ?? [];
  }

  Future<void> submitExpense(Map<String, dynamic> data) async {
    await api.postJson('/api/expenses', body: data);
  }
}
