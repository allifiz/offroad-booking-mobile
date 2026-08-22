import 'package:driver_app/assignments/assignment_pages.dart';
import 'package:driver_app/assignments/assignment_repository.dart';
import 'package:driver_app/assignments/driver_assignment.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const offered = DriverAssignment(
    id: 7,
    status: DriverAssignmentStatus.offered,
    tripStatus: DriverTripStatus.confirmed,
    bookingCode: 'ASG-000007',
    tourDate: null,
    participantCount: 3,
    packageName: 'Lava Tour Merapi',
    vehicleName: 'Jeep CJ7',
    plateNumber: 'AB 1234 CD',
    offeredAt: null,
    customerName: 'Budi',
    reward: AssignmentReward(
      status: 'estimated',
      operationalPoints: 308,
      totalPoints: 308,
      rupiahPerPoint: 1000,
    ),
  );

  test('parses Laravel pagination and nested assignment data', () {
    final page = AssignmentPageData.fromJson({
      'current_page': 1,
      'last_page': 2,
      'total': 11,
      'data': [
        {
          'id': 7,
          'status': 'offered',
          'offered_at': '2026-07-22T08:00:00.000000Z',
          'booking': {
            'booking_code': 'ASG-000007',
            'status': 'confirmed',
            'tour_date': '2026-08-01T00:00:00.000000Z',
            'participant_count': 3,
            'tour_package': {'name': 'Lava Tour Merapi'},
          },
          'vehicle': {'name': 'Jeep CJ7', 'plate_number': 'AB 1234 CD'},
        },
      ],
    });

    expect(page.items.single.packageName, 'Lava Tour Merapi');
    expect(page.items.single.canRespond, isTrue);
    expect(page.items.single.tripStatus, DriverTripStatus.confirmed);
    expect(page.items.single.hasTravelGroup, isFalse);
    expect(page.hasMore, isTrue);
    expect(page.total, 11);
  });

  testWidgets('shows assignments returned by repository', (tester) async {
    final repository = _FakeAssignmentRepository(items: [offered]);
    await tester.pumpWidget(_app(repository, const AssignmentListPage()));
    await tester.pumpAndSettle();

    expect(find.text('Lava Tour Merapi'), findsOneWidget);
    expect(find.text('Ditawarkan'), findsOneWidget);
    expect(find.textContaining('ASG-000007'), findsOneWidget);
    expect(repository.requestedScopes, [AssignmentScope.active]);

    await tester.tap(find.text('Riwayat'));
    await tester.pumpAndSettle();
    expect(repository.requestedScopes.last, AssignmentScope.history);
  });

  testWidgets('accepts an offered assignment after confirmation', (
    tester,
  ) async {
    final repository = _FakeAssignmentRepository(items: [offered]);
    await tester.pumpWidget(
      _app(repository, const AssignmentDetailPage(id: 7)),
    );
    await tester.pumpAndSettle();

    expect(find.text('308 poin'), findsOneWidget);
    expect(find.text('Estimasi poin'), findsOneWidget);

    await tester.tap(find.widgetWithText(FilledButton, 'Terima'));
    await tester.pumpAndSettle();
    expect(find.text('Terima assignment?'), findsOneWidget);

    await tester.tap(find.widgetWithText(FilledButton, 'Terima').last);
    await tester.pumpAndSettle();

    expect(repository.acceptedIds, [7]);
    expect(find.text('Diterima'), findsOneWidget);
    expect(find.text('Assignment berhasil diperbarui.'), findsOneWidget);
  });

  testWidgets('starts a confirmed accepted trip after confirmation', (
    tester,
  ) async {
    final accepted = _copyAssignment(
      offered,
      status: DriverAssignmentStatus.accepted,
      tripStatus: DriverTripStatus.confirmed,
    );
    final repository = _FakeAssignmentRepository(items: [accepted]);
    await tester.pumpWidget(
      _app(repository, const AssignmentDetailPage(id: 7)),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Mulai perjalanan'));
    await tester.pumpAndSettle();
    expect(find.text('Mulai perjalanan?'), findsOneWidget);

    await tester.tap(find.widgetWithText(FilledButton, 'Mulai'));
    await tester.pumpAndSettle();

    expect(repository.startedIds, [7]);
    expect(find.text('Sedang berjalan'), findsOneWidget);
    expect(find.text('Selesaikan perjalanan'), findsOneWidget);
  });

  testWidgets('completes an ongoing trip after confirmation', (tester) async {
    final ongoing = _copyAssignment(
      offered,
      status: DriverAssignmentStatus.accepted,
      tripStatus: DriverTripStatus.ongoing,
    );
    final repository = _FakeAssignmentRepository(items: [ongoing]);
    await tester.pumpWidget(
      _app(repository, const AssignmentDetailPage(id: 7)),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Selesaikan perjalanan'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Selesaikan'));
    await tester.pumpAndSettle();

    expect(repository.completedIds, [7]);
    expect(find.text('Selesai'), findsOneWidget);
    expect(find.text('Selesaikan perjalanan'), findsNothing);
  });

  testWidgets('travel group trip can only be completed by admin', (
    tester,
  ) async {
    final ongoing = _copyAssignment(
      offered,
      status: DriverAssignmentStatus.accepted,
      tripStatus: DriverTripStatus.ongoing,
      hasTravelGroup: true,
    );
    final repository = _FakeAssignmentRepository(items: [ongoing]);
    await tester.pumpWidget(
      _app(repository, const AssignmentDetailPage(id: 7)),
    );
    await tester.pumpAndSettle();
    await tester.drag(find.byType(ListView), const Offset(0, -500));
    await tester.pumpAndSettle();

    expect(find.text('Penyelesaian oleh Admin'), findsOneWidget);
    expect(find.text('Selesaikan perjalanan'), findsNothing);
    expect(repository.completedIds, isEmpty);
  });
}

Widget _app(AssignmentRepository repository, Widget home) => ProviderScope(
  overrides: [assignmentRepositoryProvider.overrideWithValue(repository)],
  child: MaterialApp(home: home),
);

class _FakeAssignmentRepository implements AssignmentRepository {
  _FakeAssignmentRepository({required this.items});

  final List<DriverAssignment> items;
  final List<int> acceptedIds = [];
  final List<int> startedIds = [];
  final List<int> completedIds = [];
  final List<AssignmentScope> requestedScopes = [];

  @override
  Future<DriverAssignment> accept(int id) async {
    acceptedIds.add(id);
    final item = await show(id);
    return _copyAssignment(item, status: DriverAssignmentStatus.accepted);
  }

  @override
  Future<AssignmentPageData> list({
    int page = 1,
    int perPage = 10,
    AssignmentScope scope = AssignmentScope.active,
  }) async {
    requestedScopes.add(scope);
    return AssignmentPageData(
      items: items,
      currentPage: 1,
      lastPage: 1,
      total: items.length,
    );
  }

  @override
  Future<DriverAssignment> reject(int id, String reason) async => show(id);

  @override
  Future<DriverAssignment> startTrip(int id) async {
    startedIds.add(id);
    return _copyAssignment(
      await show(id),
      tripStatus: DriverTripStatus.ongoing,
    );
  }

  @override
  Future<DriverAssignment> completeTrip(int id) async {
    completedIds.add(id);
    return _copyAssignment(
      await show(id),
      tripStatus: DriverTripStatus.completed,
    );
  }

  @override
  Future<DriverAssignment> show(int id) async =>
      items.singleWhere((item) => item.id == id);
}

DriverAssignment _copyAssignment(
  DriverAssignment item, {
  DriverAssignmentStatus? status,
  DriverTripStatus? tripStatus,
  bool? hasTravelGroup,
}) => DriverAssignment(
  id: item.id,
  status: status ?? item.status,
  tripStatus: tripStatus ?? item.tripStatus,
  bookingCode: item.bookingCode,
  tourDate: item.tourDate,
  participantCount: item.participantCount,
  packageName: item.packageName,
  vehicleName: item.vehicleName,
  plateNumber: item.plateNumber,
  offeredAt: item.offeredAt,
  hasTravelGroup: hasTravelGroup ?? item.hasTravelGroup,
  customerName: item.customerName,
  customerPhone: item.customerPhone,
  meetingPoint: item.meetingPoint,
  bookingNotes: item.bookingNotes,
  rejectionReason: item.rejectionReason,
  reward: item.reward,
);
