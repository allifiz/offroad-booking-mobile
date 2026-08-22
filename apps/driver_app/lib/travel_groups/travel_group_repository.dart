import 'package:api_client/api_client.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'driver_travel_group.dart';

final travelGroupRepositoryProvider = Provider<TravelGroupRepository>(
  (_) => throw UnimplementedError(),
);

abstract interface class TravelGroupRepository {
  Future<List<DriverTravelGroup>> list();
  Future<DriverTravelGroup> show(int id);
  Future<List<ProposalPackage>> packages();
  Future<List<ProposalVehicle>> vehicles();
  Future<DriverTravelGroup> create({
    required String name,
    required int packageId,
    required DateTime date,
    required int vehicleCount,
    required int leaderVehicleId,
    required int leaderRewardRupiah,
    int? memberLimit,
    String? notes,
  });
  Future<DriverTravelGroup> cancel(int id);
}

class ApiTravelGroupRepository implements TravelGroupRepository {
  const ApiTravelGroupRepository(this._api);
  final ApiClient _api;

  @override
  Future<List<DriverTravelGroup>> list() async {
    final response = await _api.get('/driver/travel-groups?per_page=100');
    final paginator = _map(response['data']);
    return (paginator['data'] as List? ?? const [])
        .map((item) => DriverTravelGroup.fromJson(_map(item)))
        .toList();
  }

  @override
  Future<DriverTravelGroup> show(int id) async {
    final response = await _api.get('/driver/travel-groups/$id');
    return DriverTravelGroup.fromJson(_map(response['data']));
  }

  @override
  Future<List<ProposalPackage>> packages() async {
    final response = await _api.get('/tour-packages?per_page=100');
    final data = response['data'];
    final items =
        data is Map
            ? (data['data'] as List? ?? const [])
            : (data as List? ?? const []);
    return items.map((item) => ProposalPackage.fromJson(_map(item))).toList();
  }

  @override
  Future<List<ProposalVehicle>> vehicles() async {
    final response = await _api.get('/driver/vehicles');
    return (response['data'] as List? ?? const [])
        .map((item) => ProposalVehicle.fromJson(_map(item)))
        .where((vehicle) => vehicle.isEligible)
        .toList();
  }

  @override
  Future<DriverTravelGroup> create({
    required String name,
    required int packageId,
    required DateTime date,
    required int vehicleCount,
    required int leaderVehicleId,
    required int leaderRewardRupiah,
    int? memberLimit,
    String? notes,
  }) async {
    final response = await _api.post(
      '/driver/travel-groups',
      data: {
        'name': name,
        'tour_package_id': packageId,
        'tour_date': date.toIso8601String().split('T').first,
        'required_vehicle_count': vehicleCount,
        'leader_vehicle_id': leaderVehicleId,
        'leader_reward_requested_rupiah': leaderRewardRupiah,
        if (memberLimit != null) 'member_limit': memberLimit,
        if (notes != null && notes.isNotEmpty) 'notes': notes,
      },
    );
    return DriverTravelGroup.fromJson(_map(response['data']));
  }

  @override
  Future<DriverTravelGroup> cancel(int id) async {
    final response = await _api.patch('/driver/travel-groups/$id/cancel');
    return DriverTravelGroup.fromJson(_map(response['data']));
  }
}

Map<String, dynamic> _map(Object? value) =>
    value is Map ? Map<String, dynamic>.from(value) : <String, dynamic>{};
