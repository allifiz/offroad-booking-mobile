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
    bookingCode: 'ASG-000007',
    tourDate: null,
    participantCount: 3,
    packageName: 'Lava Tour Merapi',
    vehicleName: 'Jeep CJ7',
    plateNumber: 'AB 1234 CD',
    offeredAt: null,
    customerName: 'Budi',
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
  });

  testWidgets('accepts an offered assignment after confirmation', (
    tester,
  ) async {
    final repository = _FakeAssignmentRepository(items: [offered]);
    await tester.pumpWidget(
      _app(repository, const AssignmentDetailPage(id: 7)),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.widgetWithText(FilledButton, 'Terima'));
    await tester.pumpAndSettle();
    expect(find.text('Terima assignment?'), findsOneWidget);

    await tester.tap(find.widgetWithText(FilledButton, 'Terima').last);
    await tester.pumpAndSettle();

    expect(repository.acceptedIds, [7]);
    expect(find.text('Diterima'), findsOneWidget);
    expect(find.text('Assignment berhasil diperbarui.'), findsOneWidget);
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

  @override
  Future<DriverAssignment> accept(int id) async {
    acceptedIds.add(id);
    final item = await show(id);
    return DriverAssignment(
      id: item.id,
      status: DriverAssignmentStatus.accepted,
      bookingCode: item.bookingCode,
      tourDate: item.tourDate,
      participantCount: item.participantCount,
      packageName: item.packageName,
      vehicleName: item.vehicleName,
      plateNumber: item.plateNumber,
      offeredAt: item.offeredAt,
      customerName: item.customerName,
    );
  }

  @override
  Future<AssignmentPageData> list({int page = 1, int perPage = 10}) async =>
      AssignmentPageData(
        items: items,
        currentPage: 1,
        lastPage: 1,
        total: items.length,
      );

  @override
  Future<DriverAssignment> reject(int id, String reason) async => show(id);

  @override
  Future<DriverAssignment> show(int id) async =>
      items.singleWhere((item) => item.id == id);
}
