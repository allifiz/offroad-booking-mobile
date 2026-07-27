import 'package:api_client/api_client.dart';

import 'driver_wallet.dart';

abstract interface class WalletRepository {
  Future<PointSummary> summary();
  Future<WalletPageData<PointLedgerEntry>> ledger({int perPage = 20});
  Future<WalletPageData<DriverWithdrawal>> withdrawals({int perPage = 20});
  Future<DriverWithdrawal> requestWithdrawal({
    required int points,
    required String bankName,
    required String accountNumber,
    required String accountName,
  });
}

class ApiWalletRepository implements WalletRepository {
  const ApiWalletRepository(this._api);

  final ApiClient _api;

  @override
  Future<PointSummary> summary() async {
    final response = await _api.get('/driver/points/summary');
    return PointSummary.fromJson(_map(response['data']));
  }

  @override
  Future<WalletPageData<PointLedgerEntry>> ledger({int perPage = 20}) async {
    final response = await _api.get('/driver/points/ledger?per_page=$perPage');
    return _page(response, PointLedgerEntry.fromJson);
  }

  @override
  Future<WalletPageData<DriverWithdrawal>> withdrawals({
    int perPage = 20,
  }) async {
    final response = await _api.get('/driver/withdrawals?per_page=$perPage');
    return _page(response, DriverWithdrawal.fromJson);
  }

  @override
  Future<DriverWithdrawal> requestWithdrawal({
    required int points,
    required String bankName,
    required String accountNumber,
    required String accountName,
  }) async {
    final response = await _api.post(
      '/driver/withdrawals',
      data: {
        'points': points,
        'bank_name': bankName,
        'account_number': accountNumber,
        'account_name': accountName,
      },
    );
    return DriverWithdrawal.fromJson(_map(response['data']));
  }

  WalletPageData<T> _page<T>(
    Map<String, dynamic> response,
    T Function(Map<String, dynamic>) parse,
  ) {
    final paginator = _map(response['data']);
    final rawItems = paginator['data'] as List? ?? const [];
    return WalletPageData(
      items: rawItems.map((item) => parse(_map(item))).toList(),
      currentPage: _integer(paginator['current_page'], fallback: 1),
      lastPage: _integer(paginator['last_page'], fallback: 1),
    );
  }
}

Map<String, dynamic> _map(Object? value) =>
    value is Map ? Map<String, dynamic>.from(value) : <String, dynamic>{};

int _integer(Object? value, {required int fallback}) =>
    value is num
        ? value.toInt()
        : int.tryParse(value?.toString() ?? '') ?? fallback;
