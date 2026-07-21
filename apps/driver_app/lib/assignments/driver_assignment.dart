enum DriverAssignmentStatus { offered, accepted, rejected, cancelled, unknown }

class DriverAssignment {
  const DriverAssignment({
    required this.id,
    required this.status,
    required this.bookingCode,
    required this.tourDate,
    required this.participantCount,
    required this.packageName,
    required this.vehicleName,
    required this.plateNumber,
    required this.offeredAt,
    this.customerName,
    this.customerPhone,
    this.meetingPoint,
    this.bookingNotes,
    this.rejectionReason,
  });

  factory DriverAssignment.fromJson(Map<String, dynamic> json) {
    final booking = _map(json['booking']);
    final package = _map(booking['tour_package']);
    final vehicle = _map(json['vehicle']);
    final customer = _map(booking['customer']);
    final statusName = json['status']?.toString().toLowerCase();

    return DriverAssignment(
      id: (json['id'] as num).toInt(),
      status: DriverAssignmentStatus.values.firstWhere(
        (status) => status.name == statusName,
        orElse: () => DriverAssignmentStatus.unknown,
      ),
      bookingCode: booking['booking_code']?.toString() ?? '-',
      tourDate: DateTime.tryParse(booking['tour_date']?.toString() ?? ''),
      participantCount: (booking['participant_count'] as num?)?.toInt() ?? 0,
      packageName: package['name']?.toString() ?? 'Paket tidak tersedia',
      vehicleName: vehicle['name']?.toString() ?? 'Kendaraan tidak tersedia',
      plateNumber: vehicle['plate_number']?.toString() ?? '-',
      offeredAt: DateTime.tryParse(json['offered_at']?.toString() ?? ''),
      customerName: customer['name']?.toString(),
      customerPhone: customer['phone']?.toString(),
      meetingPoint: package['meeting_point']?.toString(),
      bookingNotes: booking['notes']?.toString(),
      rejectionReason: json['rejection_reason']?.toString(),
    );
  }

  final int id;
  final DriverAssignmentStatus status;
  final String bookingCode;
  final DateTime? tourDate;
  final int participantCount;
  final String packageName;
  final String vehicleName;
  final String plateNumber;
  final DateTime? offeredAt;
  final String? customerName;
  final String? customerPhone;
  final String? meetingPoint;
  final String? bookingNotes;
  final String? rejectionReason;

  bool get canRespond => status == DriverAssignmentStatus.offered;

  static Map<String, dynamic> _map(Object? value) =>
      value is Map ? Map<String, dynamic>.from(value) : const {};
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
