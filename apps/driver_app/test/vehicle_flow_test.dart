import 'dart:typed_data';

import 'package:driver_app/vehicles/driver_vehicle.dart';
import 'package:driver_app/vehicles/vehicle_pages.dart';
import 'package:driver_app/vehicles/vehicle_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const rejectedDocument = VerificationDocument(
    id: 9,
    type: 'stnk',
    filePath: 'vehicles/documents/stnk.pdf',
    fileUrl: 'http://127.0.0.1:8000/storage/vehicles/documents/stnk.pdf',
    documentNumber: 'STNK-001',
    expiresAt: null,
    verificationStatus: 'rejected',
    rejectionReason: 'Foto dokumen tidak terbaca.',
  );
  const vehicle = DriverVehicle(
    id: 7,
    name: 'Jeep Merapi',
    plateNumber: 'AB 1234 CD',
    brand: 'Jeep',
    model: 'CJ7',
    year: 1985,
    capacity: 4,
    status: 'unavailable',
    verificationStatus: 'rejected',
    rejectionReason: 'STNK perlu diunggah ulang.',
    notes: null,
    documents: [rejectedDocument],
    photos: [],
  );

  test('parses vehicle documents, photos, and verification state', () {
    final parsed = DriverVehicle.fromJson({
      'id': 7,
      'name': 'Jeep Merapi',
      'plate_number': 'AB 1234 CD',
      'capacity': 4,
      'verification_status': 'pending',
      'documents': [
        {
          'id': 9,
          'type': 'stnk',
          'file_path': 'stnk.pdf',
          'file_url': 'http://localhost/storage/stnk.pdf',
          'verification_status': 'rejected',
        },
      ],
      'photos': [
        {'id': 2, 'type': 'front', 'file_path': 'front.jpg', 'sort_order': 1},
      ],
    });

    expect(parsed.plateNumber, 'AB 1234 CD');
    expect(parsed.documents.single.type, 'stnk');
    expect(parsed.documents.single.fileUrl, contains('/storage/stnk.pdf'));
    expect(parsed.photos.single.type, 'front');
  });

  testWidgets('shows vehicle and rejected document status', (tester) async {
    final repository = _FakeVehicleRepository([vehicle]);
    await tester.pumpWidget(_app(repository, const VehicleListPage()));
    await tester.pumpAndSettle();

    expect(find.text('Jeep Merapi'), findsOneWidget);
    expect(find.text('AB 1234 CD'), findsOneWidget);
    expect(find.text('4 penumpang'), findsOneWidget);
    expect(find.text('Ditolak'), findsOneWidget);
  });

  testWidgets('creates vehicle from validated form values', (tester) async {
    final repository = _FakeVehicleRepository([]);
    await tester.pumpWidget(_app(repository, const VehicleFormPage()));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Nama kendaraan'),
      'Jeep Baru',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Nomor polisi'),
      'd 1234 xyz',
    );
    final capacityField = find.widgetWithText(
      TextFormField,
      'Kapasitas penumpang',
    );
    await tester.scrollUntilVisible(
      capacityField,
      250,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.enterText(capacityField, '5');
    await tester.drag(find.byType(ListView), const Offset(0, -700));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Simpan kendaraan'));
    await tester.pumpAndSettle();

    expect(repository.created.single.name, 'Jeep Baru');
    expect(repository.created.single.plateNumber, 'D 1234 XYZ');
    expect(repository.created.single.capacity, 5);
  });

  testWidgets('shows rejected vehicle document re-upload action', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(800, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final repository = _FakeVehicleRepository([vehicle]);
    await tester.pumpWidget(
      _app(repository, const VehicleDetailPage(vehicleId: 7)),
    );
    await tester.pumpAndSettle();

    expect(find.textContaining('STNK perlu diunggah ulang.'), findsOneWidget);
    expect(find.textContaining('Foto dokumen tidak terbaca.'), findsOneWidget);
    expect(find.text('Unggah dokumen pengganti'), findsOneWidget);
    expect(find.text('Buka dokumen'), findsOneWidget);
  });

  testWidgets('document metadata dialog owns its controller lifecycle', (
    tester,
  ) async {
    final repository = _FakeVehicleRepository([vehicle]);
    await tester.pumpWidget(
      _app(repository, const VehicleDetailPage(vehicleId: 7)),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Dokumen'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('STNK').last);
    await tester.pumpAndSettle();

    expect(find.text('Data STNK'), findsOneWidget);
    expect(find.text('Pilih tanggal berlaku (opsional)'), findsOneWidget);
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Nomor dokumen'),
      'STNK-LIFECYCLE-001',
    );
    await tester.tap(find.text('Batal'));
    await tester.pumpAndSettle();

    expect(find.text('Data STNK'), findsNothing);
    expect(tester.takeException(), isNull);
  });
}

Widget _app(VehicleRepository repository, Widget home) => ProviderScope(
  overrides: [vehicleRepositoryProvider.overrideWithValue(repository)],
  child: MaterialApp(home: home),
);

class _FakeVehicleRepository implements VehicleRepository {
  _FakeVehicleRepository(this.vehicles);
  final List<DriverVehicle> vehicles;
  final List<VehicleInput> created = [];

  @override
  Future<DriverVehicle> create(VehicleInput input) async {
    created.add(input);
    return DriverVehicle(
      id: 99,
      name: input.name,
      plateNumber: input.plateNumber,
      brand: input.brand,
      model: input.model,
      year: input.year,
      capacity: input.capacity,
      status: 'unavailable',
      verificationStatus: 'pending',
      rejectionReason: null,
      notes: input.notes,
      documents: const [],
      photos: const [],
    );
  }

  @override
  Future<void> delete(int id) async {}

  @override
  Future<void> deleteVehiclePhoto(int vehicleId, int photoId) async {}

  @override
  Future<List<VerificationDocument>> driverDocuments() async => const [];

  @override
  Future<List<DriverVehicle>> list() async => vehicles;

  @override
  Future<void> reorderVehiclePhotos(int vehicleId, List<int> photoIds) async {}

  @override
  Future<void> reuploadDriverDocument({
    required int documentId,
    required Uint8List bytes,
    required String fileName,
  }) async {}

  @override
  Future<void> reuploadVehicleDocument({
    required int vehicleId,
    required int documentId,
    required Uint8List bytes,
    required String fileName,
  }) async {}

  @override
  Future<DriverVehicle> show(int id) async =>
      vehicles.singleWhere((vehicle) => vehicle.id == id);

  @override
  Future<DriverVehicle> update(int id, VehicleInput input) async =>
      create(input);

  @override
  Future<void> uploadVehicleDocument({
    required int vehicleId,
    required String type,
    required Uint8List bytes,
    required String fileName,
    String? documentNumber,
    String? expiresAt,
  }) async {}

  @override
  Future<void> uploadVehiclePhoto({
    required int vehicleId,
    required String type,
    required Uint8List bytes,
    required String fileName,
  }) async {}
}
