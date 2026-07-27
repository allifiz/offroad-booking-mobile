import 'dart:typed_data';

import 'package:api_client/api_client.dart';

import 'driver_vehicle.dart';

abstract interface class VehicleRepository {
  Future<List<DriverVehicle>> list();
  Future<DriverVehicle> show(int id);
  Future<DriverVehicle> create(VehicleInput input);
  Future<DriverVehicle> update(int id, VehicleInput input);
  Future<void> delete(int id);
  Future<List<VerificationDocument>> driverDocuments();
  Future<void> uploadVehicleDocument({
    required int vehicleId,
    required String type,
    required Uint8List bytes,
    required String fileName,
    String? documentNumber,
    String? expiresAt,
  });
  Future<void> reuploadVehicleDocument({
    required int vehicleId,
    required int documentId,
    required Uint8List bytes,
    required String fileName,
  });
  Future<void> reuploadDriverDocument({
    required int documentId,
    required Uint8List bytes,
    required String fileName,
  });
  Future<void> uploadVehiclePhoto({
    required int vehicleId,
    required String type,
    required Uint8List bytes,
    required String fileName,
  });
  Future<void> reorderVehiclePhotos(int vehicleId, List<int> photoIds);
  Future<void> deleteVehiclePhoto(int vehicleId, int photoId);
}

class ApiVehicleRepository implements VehicleRepository {
  const ApiVehicleRepository(this._api);
  final ApiClient _api;

  @override
  Future<List<DriverVehicle>> list() async {
    final response = await _api.get('/driver/vehicles');
    return (response['data'] as List? ?? const [])
        .map((item) => DriverVehicle.fromJson(_map(item)))
        .toList();
  }

  @override
  Future<DriverVehicle> show(int id) async {
    final response = await _api.get('/driver/vehicles/$id');
    return DriverVehicle.fromJson(_map(response['data']));
  }

  @override
  Future<DriverVehicle> create(VehicleInput input) async {
    final response = await _api.post('/driver/vehicles', data: input.toJson());
    return DriverVehicle.fromJson(_map(response['data']));
  }

  @override
  Future<DriverVehicle> update(int id, VehicleInput input) async {
    final response = await _api.patch(
      '/driver/vehicles/$id',
      data: input.toJson(),
    );
    return DriverVehicle.fromJson(_map(response['data']));
  }

  @override
  Future<void> delete(int id) async {
    await _api.delete('/driver/vehicles/$id');
  }

  @override
  Future<List<VerificationDocument>> driverDocuments() async {
    final response = await _api.get('/driver/profile');
    final user = _map(response['data']);
    final profile = _map(user['driver_profile']);
    return (profile['documents'] as List? ?? const [])
        .map((item) => VerificationDocument.fromJson(_map(item)))
        .toList();
  }

  @override
  Future<void> uploadVehicleDocument({
    required int vehicleId,
    required String type,
    required Uint8List bytes,
    required String fileName,
    String? documentNumber,
    String? expiresAt,
  }) async {
    await _api.postMultipart(
      '/driver/vehicles/$vehicleId/documents',
      fields: {
        'type': type,
        if (documentNumber?.isNotEmpty == true)
          'document_number': documentNumber,
        if (expiresAt?.isNotEmpty == true) 'expires_at': expiresAt,
      },
      files: {'file': ApiUpload(bytes: bytes, fileName: fileName)},
    );
  }

  @override
  Future<void> reuploadVehicleDocument({
    required int vehicleId,
    required int documentId,
    required Uint8List bytes,
    required String fileName,
  }) async {
    await _api.postMultipart(
      '/driver/vehicles/$vehicleId/documents/$documentId/reupload',
      files: {'file': ApiUpload(bytes: bytes, fileName: fileName)},
    );
  }

  @override
  Future<void> reuploadDriverDocument({
    required int documentId,
    required Uint8List bytes,
    required String fileName,
  }) async {
    await _api.postMultipart(
      '/driver/documents/$documentId/reupload',
      files: {'file': ApiUpload(bytes: bytes, fileName: fileName)},
    );
  }

  @override
  Future<void> uploadVehiclePhoto({
    required int vehicleId,
    required String type,
    required Uint8List bytes,
    required String fileName,
  }) async {
    await _api.postMultipart(
      '/driver/vehicles/$vehicleId/photos',
      fields: {'type': type},
      files: {'photo': ApiUpload(bytes: bytes, fileName: fileName)},
    );
  }

  @override
  Future<void> reorderVehiclePhotos(int vehicleId, List<int> photoIds) async {
    await _api.put(
      '/driver/vehicles/$vehicleId/photos/order',
      data: {
        'photos': [
          for (var index = 0; index < photoIds.length; index++)
            {'id': photoIds[index], 'sort_order': index},
        ],
      },
    );
  }

  @override
  Future<void> deleteVehiclePhoto(int vehicleId, int photoId) async {
    await _api.delete('/driver/vehicles/$vehicleId/photos/$photoId');
  }
}

Map<String, dynamic> _map(Object? value) =>
    value is Map ? Map<String, dynamic>.from(value) : {};
