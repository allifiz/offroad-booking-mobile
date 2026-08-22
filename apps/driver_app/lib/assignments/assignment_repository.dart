import 'package:api_client/api_client.dart';

import 'driver_assignment.dart';

abstract interface class AssignmentRepository {
  Future<AssignmentPageData> list({
    int page = 1,
    int perPage = 10,
    AssignmentScope scope = AssignmentScope.active,
  });
  Future<DriverAssignment> show(int id);
  Future<DriverAssignment> accept(int id);
  Future<DriverAssignment> reject(int id, String reason);
  Future<DriverAssignment> startTrip(int id);
  Future<DriverAssignment> completeTrip(int id);
}

enum AssignmentScope { active, history, all }

class ApiAssignmentRepository implements AssignmentRepository {
  const ApiAssignmentRepository(this._apiClient);

  final ApiClient _apiClient;

  @override
  Future<AssignmentPageData> list({
    int page = 1,
    int perPage = 10,
    AssignmentScope scope = AssignmentScope.active,
  }) async {
    final scopeQuery =
        scope == AssignmentScope.all ? '' : '&scope=${scope.name}';
    final response = await _apiClient.get(
      '/driver/assignments?page=$page&per_page=$perPage$scopeQuery',
    );
    return AssignmentPageData.fromJson(
      Map<String, dynamic>.from(response['data'] as Map),
    );
  }

  @override
  Future<DriverAssignment> show(int id) async {
    final response = await _apiClient.get('/driver/assignments/$id');
    return _assignment(response);
  }

  @override
  Future<DriverAssignment> accept(int id) async {
    final response = await _apiClient.patch('/driver/assignments/$id/accept');
    return _assignment(response);
  }

  @override
  Future<DriverAssignment> reject(int id, String reason) async {
    final response = await _apiClient.patch(
      '/driver/assignments/$id/reject',
      data: {'rejection_reason': reason},
    );
    return _assignment(response);
  }

  @override
  Future<DriverAssignment> startTrip(int id) async {
    final response = await _apiClient.patch(
      '/driver/assignments/$id/start-trip',
    );
    return _assignment(response);
  }

  @override
  Future<DriverAssignment> completeTrip(int id) async {
    final response = await _apiClient.patch(
      '/driver/assignments/$id/complete-trip',
    );
    return _assignment(response);
  }

  DriverAssignment _assignment(Map<String, dynamic> response) =>
      DriverAssignment.fromJson(
        Map<String, dynamic>.from(response['data'] as Map),
      );
}
