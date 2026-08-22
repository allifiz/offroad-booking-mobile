enum DriverAssignmentStatus { offered, accepted, rejected, cancelled, unknown }

enum DriverTripStatus {
  pending,
  confirmed,
  ongoing,
  completed,
  cancelled,
  unknown,
}

class DriverAssignment {
  const DriverAssignment({
    required this.id,
    required this.status,
    required this.tripStatus,
    required this.bookingCode,
    required this.tourDate,
    required this.participantCount,
    required this.packageName,
    required this.vehicleName,
    required this.plateNumber,
    required this.offeredAt,
    this.hasTravelGroup = false,
    this.customerName,
    this.customerPhone,
    this.meetingPoint,
    this.bookingNotes,
    this.rejectionReason,
    this.reward,
  });

  factory DriverAssignment.fromJson(Map<String, dynamic> json) {
    final booking = _map(json['booking']);
    final package = _map(booking['tour_package']);
    final vehicle = _map(json['vehicle']);
    final customer = _map(booking['customer']);
    final statusName = json['status']?.toString().toLowerCase();
    final tripStatusName = booking['status']?.toString().toLowerCase();

    return DriverAssignment(
      id: (json['id'] as num).toInt(),
      status: DriverAssignmentStatus.values.firstWhere(
        (status) => status.name == statusName,
        orElse: () => DriverAssignmentStatus.unknown,
      ),
      tripStatus: DriverTripStatus.values.firstWhere(
        (status) => status.name == tripStatusName,
        orElse: () => DriverTripStatus.unknown,
      ),
      bookingCode: booking['booking_code']?.toString() ?? '-',
      tourDate: DateTime.tryParse(booking['tour_date']?.toString() ?? ''),
      participantCount: (booking['participant_count'] as num?)?.toInt() ?? 0,
      packageName: package['name']?.toString() ?? 'Paket tidak tersedia',
      vehicleName: vehicle['name']?.toString() ?? 'Kendaraan tidak tersedia',
      plateNumber: vehicle['plate_number']?.toString() ?? '-',
      offeredAt: DateTime.tryParse(json['offered_at']?.toString() ?? ''),
      hasTravelGroup: booking['travel_group_id'] != null,
      customerName: customer['name']?.toString(),
      customerPhone: customer['phone']?.toString(),
      meetingPoint: package['meeting_point']?.toString(),
      bookingNotes: booking['notes']?.toString(),
      rejectionReason: json['rejection_reason']?.toString(),
      reward:
          json['reward'] is Map
              ? AssignmentReward.fromJson(_map(json['reward']))
              : null,
    );
  }

  final int id;
  final DriverAssignmentStatus status;
  final DriverTripStatus tripStatus;
  final String bookingCode;
  final DateTime? tourDate;
  final int participantCount;
  final String packageName;
  final String vehicleName;
  final String plateNumber;
  final DateTime? offeredAt;
  final bool hasTravelGroup;
  final String? customerName;
  final String? customerPhone;
  final String? meetingPoint;
  final String? bookingNotes;
  final String? rejectionReason;
  final AssignmentReward? reward;

  bool get canRespond => status == DriverAssignmentStatus.offered;
  bool get canStartTrip =>
      status == DriverAssignmentStatus.accepted &&
      tripStatus == DriverTripStatus.confirmed;
  bool get canCompleteTrip =>
      status == DriverAssignmentStatus.accepted &&
      tripStatus == DriverTripStatus.ongoing &&
      !hasTravelGroup;

  static Map<String, dynamic> _map(Object? value) =>
      value is Map ? Map<String, dynamic>.from(value) : const {};
}

class AssignmentReward {
  const AssignmentReward({
    required this.status,
    required this.operationalPoints,
    required this.totalPoints,
    required this.rupiahPerPoint,
  });

  factory AssignmentReward.fromJson(Map<String, dynamic> json) =>
      AssignmentReward(
        status: json['status']?.toString() ?? 'estimated',
        operationalPoints:
            (json['operational_reward_points'] as num?)?.toInt() ?? 0,
        totalPoints: (json['total_reward_points'] as num?)?.toInt() ?? 0,
        rupiahPerPoint: (json['rupiah_per_point'] as num?)?.toInt() ?? 0,
      );

  final String status;
  final int operationalPoints;
  final int totalPoints;
  final int rupiahPerPoint;

  bool get isLocked => status == 'quoted' || status == 'earned';
}

class AssignmentPageData {
  const AssignmentPageData({
    required this.items,
    required this.currentPage,
    required this.lastPage,
    required this.total,
  });

  factory AssignmentPageData.fromJson(Map<String, dynamic> json) {
    final rawItems = json['data'] as List? ?? const [];
    return AssignmentPageData(
      items:
          rawItems
              .map(
                (item) => DriverAssignment.fromJson(
                  Map<String, dynamic>.from(item as Map),
                ),
              )
              .toList(),
      currentPage: (json['current_page'] as num?)?.toInt() ?? 1,
      lastPage: (json['last_page'] as num?)?.toInt() ?? 1,
      total: (json['total'] as num?)?.toInt() ?? rawItems.length,
    );
  }

  final List<DriverAssignment> items;
  final int currentPage;
  final int lastPage;
  final int total;

  bool get hasMore => currentPage < lastPage;
}
