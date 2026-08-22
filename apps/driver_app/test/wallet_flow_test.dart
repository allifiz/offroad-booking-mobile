import 'package:driver_app/wallet/driver_wallet.dart';
import 'package:driver_app/wallet/wallet_pages.dart';
import 'package:driver_app/wallet/wallet_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const summary = PointSummary(
    availablePoints: 1200,
    heldPoints: 200,
    rupiahPerPoint: 1000,
    availableAmount: 1200000,
    heldAmount: 200000,
  );

  test('parses point summary values supplied by the backend', () {
    final parsed = PointSummary.fromJson({
      'available_points': 1200,
      'held_points': 200,
      'rupiah_per_point': 1000,
      'available_amount': 1200000,
      'held_amount': 200000,
    });

    expect(parsed.availablePoints, 1200);
    expect(parsed.rupiahPerPoint, 1000);
    expect(parsed.availableAmount, 1200000);
  });

  test('masks all but the first four account number characters', () {
    final withdrawal = DriverWithdrawal.fromJson({
      'id': 3,
      'points': 250,
      'amount': '250000.00',
      'status': 'pending',
      'bank_name': 'Mandiri',
      'account_number': '1234567890',
      'account_name': 'Driver Test',
    });

    expect(withdrawal.amount, 250000);
    expect(withdrawal.maskedAccountNumber, '1234******');
  });

  testWidgets('loads server wallet summary, ledger, and withdrawals', (
    tester,
  ) async {
    final repository = _FakeWalletRepository(summary);
    await tester.pumpWidget(_app(repository, const DriverWalletPage()));
    await tester.pumpAndSettle();

    expect(find.text('1200 poin'), findsOneWidget);
    expect(find.text('Rp 1.200.000'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Trip selesai'),
      250,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Trip selesai'), findsOneWidget);
  });

  testWidgets('submits withdrawal only after confirmation', (tester) async {
    final repository = _FakeWalletRepository(summary);
    await tester.pumpWidget(
      _app(repository, const WithdrawalRequestPage(summary: summary)),
    );
    await tester.pumpAndSettle();

    Future<void> reveal(String label) async {
      await tester.scrollUntilVisible(
        find.widgetWithText(TextFormField, label),
        220,
        scrollable: find.byType(Scrollable).first,
      );
    }

    await reveal('Nama bank');
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Nama bank'),
      'Mandiri',
    );
    await reveal('Nomor rekening');
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Nomor rekening'),
      '1234567890',
    );
    await reveal('Nama pemilik rekening');
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Nama pemilik rekening'),
      'Driver Test',
    );
    await reveal('Jumlah poin');
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Jumlah poin'),
      '250',
    );
    await tester.scrollUntilVisible(
      find.text('Lanjutkan'),
      250,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('Lanjutkan'));
    await tester.pumpAndSettle();

    expect(find.text('Ajukan penarikan?'), findsOneWidget);
    expect(repository.requestedPoints, isEmpty);

    await tester.tap(find.widgetWithText(FilledButton, 'Ajukan'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(repository.requestedPoints, [250]);
    expect(find.text('Pengajuan berhasil dibuat'), findsOneWidget);
    expect(
      find.text('Poin sedang ditahan dan pengajuan menunggu proses admin.'),
      findsOneWidget,
    );
  });
}

Widget _app(WalletRepository repository, Widget home) => ProviderScope(
  overrides: [walletRepositoryProvider.overrideWithValue(repository)],
  child: MaterialApp(home: home),
);

class _FakeWalletRepository implements WalletRepository {
  _FakeWalletRepository(this.pointSummary);

  final PointSummary pointSummary;
  final List<int> requestedPoints = [];

  @override
  Future<WalletPageData<PointLedgerEntry>> ledger({int perPage = 20}) async =>
      WalletPageData(
        items: [
          PointLedgerEntry(
            id: 1,
            type: 'credit',
            points: 500,
            availableBalanceAfter: 1200,
            heldBalanceAfter: 200,
            description: 'Trip selesai',
            occurredAt: DateTime(2026, 7, 27),
          ),
        ],
        currentPage: 1,
        lastPage: 1,
      );

  @override
  Future<DriverWithdrawal> requestWithdrawal({
    required int points,
    required String bankName,
    required String accountNumber,
    required String accountName,
  }) async {
    requestedPoints.add(points);
    return DriverWithdrawal(
      id: 4,
      points: points,
      amount: points * pointSummary.rupiahPerPoint,
      status: 'pending',
      bankName: bankName,
      accountNumber: accountNumber,
      accountName: accountName,
      requestedAt: DateTime(2026, 7, 27),
      rejectionReason: null,
    );
  }

  @override
  Future<PointSummary> summary() async => pointSummary;

  @override
  Future<WalletPageData<DriverWithdrawal>> withdrawals({
    int perPage = 20,
  }) async => WalletPageData(
    items: [
      DriverWithdrawal(
        id: 3,
        points: 250,
        amount: 250000,
        status: 'pending',
        bankName: 'Mandiri',
        accountNumber: '1234567890',
        accountName: 'Driver Test',
        requestedAt: DateTime(2026, 7, 27),
        rejectionReason: null,
      ),
    ],
    currentPage: 1,
    lastPage: 1,
  );
}
