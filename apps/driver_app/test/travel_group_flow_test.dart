import 'package:driver_app/travel_groups/driver_travel_group.dart';
import 'package:driver_app/travel_groups/travel_group_pages.dart';
import 'package:driver_app/travel_groups/travel_group_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('parses driver proposal fields and cancellation rule', () {
    final proposal = DriverTravelGroup.fromJson({
      'id': 8,
      'name': 'Sunrise Merapi',
      'status': 'pending',
      'tour_date': '2026-09-10',
      'required_vehicle_count': 5,
      'leader_vehicle': {'name': 'Jeep Leader', 'plate_number': 'AB 1234 CD'},
      'leader_reward_requested_rupiah': 200000,
      'reward': {'status': 'estimated', 'total_reward_points': 508},
      'tour_package': {'name': 'Merapi Sunrise'},
    });

    expect(proposal.packageName, 'Merapi Sunrise');
    expect(proposal.requiredVehicleCount, 5);
    expect(proposal.leaderVehicleName, 'Jeep Leader');
    expect(proposal.leaderPlateNumber, 'AB 1234 CD');
    expect(proposal.leaderRewardRequestedRupiah, 200000);
    expect(proposal.leaderRewardTotalPoints, 508);
    expect(proposal.canCancel, isTrue);
  });

  test('leader and active additional assignments fill fleet slots', () {
    final group = DriverTravelGroup.fromJson({
      'id': 8,
      'name': 'Sunrise Merapi',
      'status': 'open',
      'required_vehicle_count': 2,
      'leader': {'id': 7, 'name': 'Andis'},
      'bookings': [
        {
          'booking_code': 'OB-001',
          'driver_assignments': [
            {
              'id': 9,
              'status': 'accepted',
              'driver': {'id': 7, 'name': 'Andis'},
              'vehicle': {'name': 'Jeep Leader', 'plate_number': 'B 001 AA'},
            },
            {
              'id': 10,
              'status': 'offered',
              'driver': {'id': 9, 'name': 'Alip'},
              'vehicle': {'name': 'Jeep', 'plate_number': 'B 123 AA'},
            },
          ],
        },
      ],
    });

    expect(group.leaderName, 'Andis');
    expect(group.filledVehicleCount, 2);
    expect(group.fleetReady, isTrue);
    expect(group.additionalAssignments.single.driverName, 'Alip');
  });

  testWidgets('shows proposal status and allows cancellation', (tester) async {
    final repository = _FakeTravelGroupRepository();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          travelGroupRepositoryProvider.overrideWithValue(repository),
        ],
        child: const MaterialApp(home: DriverTravelGroupPage()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Sunrise Merapi'), findsOneWidget);
    expect(find.text('Menunggu review'), findsOneWidget);
    await tester.tap(find.text('Lihat progres operasional'));
    await tester.pumpAndSettle();
    expect(find.text('Detail Travel Group'), findsOneWidget);
    expect(find.text('1/5'), findsOneWidget);
    expect(find.text('Andis'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.tap(find.text('Batalkan pengajuan'));
    await tester.pumpAndSettle();
    expect(find.text('Batalkan pengajuan?'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, 'Batalkan'));
    await tester.pumpAndSettle();
    expect(repository.cancelledIds, [8]);
  });
}

class _FakeTravelGroupRepository implements TravelGroupRepository {
  final cancelledIds = <int>[];

  @override
  Future<List<DriverTravelGroup>> list() async => [
    DriverTravelGroup.fromJson({
      'id': 8,
      'name': 'Sunrise Merapi',
      'status': cancelledIds.isEmpty ? 'pending' : 'cancelled',
      'tour_date': '2026-09-10',
      'required_vehicle_count': 5,
      'tour_package': {'name': 'Merapi Sunrise'},
    }),
  ];

  @override
  Future<DriverTravelGroup> show(int id) async => DriverTravelGroup.fromJson({
    'id': id,
    'name': 'Sunrise Merapi',
    'status': 'pending',
    'required_vehicle_count': 5,
    'leader': {'name': 'Andis'},
    'tour_package': {'name': 'Merapi Sunrise'},
    'bookings': const [],
  });

  @override
  Future<DriverTravelGroup> cancel(int id) async {
    cancelledIds.add(id);
    return (await list()).single;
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
  }) => throw UnimplementedError();

  @override
  Future<List<ProposalPackage>> packages() async => const [];

  @override
  Future<List<ProposalVehicle>> vehicles() async => const [];
}
