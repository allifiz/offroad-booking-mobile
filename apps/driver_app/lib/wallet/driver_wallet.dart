class PointSummary {
  const PointSummary({
    required this.availablePoints,
    required this.heldPoints,
    required this.rupiahPerPoint,
    required this.availableAmount,
    required this.heldAmount,
  });

  factory PointSummary.fromJson(Map<String, dynamic> json) => PointSummary(
    availablePoints: _integer(json['available_points']),
    heldPoints: _integer(json['held_points']),
    rupiahPerPoint: _integer(json['rupiah_per_point']),
    availableAmount: _integer(json['available_amount']),
    heldAmount: _integer(json['held_amount']),
  );

  final int availablePoints;
  final int heldPoints;
  final int rupiahPerPoint;
  final int availableAmount;
  final int heldAmount;
}

class PointLedgerEntry {
  const PointLedgerEntry({
    required this.id,
    required this.type,
    required this.points,
    required this.availableBalanceAfter,
    required this.heldBalanceAfter,
    required this.description,
    required this.occurredAt,
  });

  factory PointLedgerEntry.fromJson(Map<String, dynamic> json) =>
      PointLedgerEntry(
        id: _integer(json['id']),
        type: json['type']?.toString() ?? 'unknown',
        points: _integer(json['points']),
        availableBalanceAfter: _integer(json['available_balance_after']),
        heldBalanceAfter: _integer(json['held_balance_after']),
        description: json['description']?.toString() ?? '',
        occurredAt: DateTime.tryParse(json['occurred_at']?.toString() ?? ''),
      );

  final int id;
  final String type;
  final int points;
  final int availableBalanceAfter;
  final int heldBalanceAfter;
  final String description;
  final DateTime? occurredAt;

  bool get addsAvailablePoints => type == 'credit' || type == 'release';
}

class DriverWithdrawal {
  const DriverWithdrawal({
    required this.id,
    required this.points,
    required this.amount,
    required this.status,
    required this.bankName,
    required this.accountNumber,
    required this.accountName,
    required this.requestedAt,
    required this.rejectionReason,
  });

  factory DriverWithdrawal.fromJson(Map<String, dynamic> json) =>
      DriverWithdrawal(
        id: _integer(json['id']),
        points: _integer(json['points']),
        amount: _integer(json['amount']),
        status: json['status']?.toString() ?? 'unknown',
        bankName: json['bank_name']?.toString() ?? '',
        accountNumber: json['account_number']?.toString() ?? '',
        accountName: json['account_name']?.toString() ?? '',
        requestedAt: DateTime.tryParse(json['requested_at']?.toString() ?? ''),
        rejectionReason: json['rejection_reason']?.toString(),
      );

  final int id;
  final int points;
  final int amount;
  final String status;
  final String bankName;
  final String accountNumber;
  final String accountName;
  final DateTime? requestedAt;
  final String? rejectionReason;

  String get maskedAccountNumber {
    if (accountNumber.length <= 4) return accountNumber;
    return '${accountNumber.substring(0, 4)}'
        '${'*' * (accountNumber.length - 4)}';
  }
}

class WalletPageData<T> {
  const WalletPageData({
    required this.items,
    required this.currentPage,
    required this.lastPage,
  });

  final List<T> items;
  final int currentPage;
  final int lastPage;
}

int _integer(Object? value) {
  if (value is num) return value.toInt();
  return num.tryParse(value?.toString() ?? '')?.toInt() ?? 0;
}
