class DriverTravelGroup {
  const DriverTravelGroup({
    required this.id,
    required this.name,
    required this.status,
    required this.requiredVehicleCount,
    required this.leaderRewardRequestedRupiah,
    this.tourDate,
    this.packageName,
    this.notes,
    this.rejectionReason,
    this.leaderName,
    this.leaderVehicleName,
    this.leaderPlateNumber,
    this.bookingCode,
    this.bookingStatus,
    this.paymentStatus,
    this.leaderRewardApprovedRupiah,
    this.leaderRewardTotalPoints,
    this.rewardStatus,
    this.assignments = const [],
  });

  factory DriverTravelGroup.fromJson(Map<String, dynamic> json) {
    final package = json['tour_package'];
    final packageJson =
        package is Map
            ? Map<String, dynamic>.from(package)
            : const <String, dynamic>{};
    final leaderJson = _map(json['leader']);
    final leaderVehicleJson = _map(json['leader_vehicle']);
    final leaderId = (leaderJson['id'] as num?)?.toInt();
    final bookings = json['bookings'] as List? ?? const [];
    final bookingJson =
        bookings.isEmpty ? const <String, dynamic>{} : _map(bookings.first);
    final assignments = bookingJson['driver_assignments'] as List? ?? const [];
    final rewardJson = _map(json['reward']);
    return DriverTravelGroup(
      id: (json['id'] as num?)?.toInt() ?? 0,
      name: json['name']?.toString() ?? '',
      status: json['status']?.toString() ?? 'unknown',
      requiredVehicleCount:
          (json['required_vehicle_count'] as num?)?.toInt() ?? 1,
      leaderRewardRequestedRupiah:
          (json['leader_reward_requested_rupiah'] as num?)?.toInt() ?? 0,
      leaderRewardApprovedRupiah:
          (json['leader_reward_approved_rupiah'] as num?)?.toInt(),
      leaderRewardTotalPoints:
          (rewardJson['total_reward_points'] as num?)?.toInt(),
      rewardStatus: rewardJson['status']?.toString(),
      tourDate: DateTime.tryParse(json['tour_date']?.toString() ?? ''),
      packageName: packageJson['name']?.toString(),
      notes: json['notes']?.toString(),
      rejectionReason: json['rejection_reason']?.toString(),
      leaderName: leaderJson['name']?.toString(),
      leaderVehicleName: leaderVehicleJson['name']?.toString(),
      leaderPlateNumber: leaderVehicleJson['plate_number']?.toString(),
      bookingCode: bookingJson['booking_code']?.toString(),
      bookingStatus: bookingJson['status']?.toString(),
      paymentStatus: bookingJson['payment_status']?.toString(),
      assignments:
          assignments
              .map(
                (item) => TravelGroupAssignment.fromJson(
                  _map(item),
                  leaderId: leaderId,
                ),
              )
              .toList(),
    );
  }

  final int id;
  final String name;
  final String status;
  final int requiredVehicleCount;
  final int leaderRewardRequestedRupiah;
  final int? leaderRewardApprovedRupiah;
  final int? leaderRewardTotalPoints;
  final String? rewardStatus;
  final DateTime? tourDate;
  final String? packageName;
  final String? notes;
  final String? rejectionReason;
  final String? leaderName;
  final String? leaderVehicleName;
  final String? leaderPlateNumber;
  final String? bookingCode;
  final String? bookingStatus;
  final String? paymentStatus;
  final List<TravelGroupAssignment> assignments;

  bool get canCancel => status == 'pending' || status == 'draft';
  bool get hasBooking => bookingCode?.isNotEmpty == true;
  List<TravelGroupAssignment> get additionalAssignments =>
      assignments.where((item) => !item.isLeader).toList();
  int get filledVehicleCount {
    final activeAssignments = assignments.where(
      (item) => item.status == 'offered' || item.status == 'accepted',
    );
    final plannedLeaderSlot = hasBooking ? 0 : (leaderName != null ? 1 : 0);
    return (plannedLeaderSlot + activeAssignments.length).clamp(
      0,
      requiredVehicleCount,
    );
  }

  bool get fleetReady => filledVehicleCount >= requiredVehicleCount;
}

class TravelGroupAssignment {
  const TravelGroupAssignment({
    required this.id,
    required this.status,
    required this.driverName,
    required this.vehicleName,
    required this.plateNumber,
    required this.isLeader,
  });

  factory TravelGroupAssignment.fromJson(
    Map<String, dynamic> json, {
    int? leaderId,
  }) {
    final driver = _map(json['driver']);
    final vehicle = _map(json['vehicle']);
    return TravelGroupAssignment(
      id: (json['id'] as num?)?.toInt() ?? 0,
      status: json['status']?.toString() ?? 'unknown',
      driverName: driver['name']?.toString() ?? 'Driver tidak tersedia',
      vehicleName: vehicle['name']?.toString() ?? 'Kendaraan tidak tersedia',
      plateNumber: vehicle['plate_number']?.toString() ?? '-',
      isLeader:
          json['is_leader'] == true ||
          (leaderId != null && (driver['id'] as num?)?.toInt() == leaderId),
    );
  }

  final int id;
  final String status;
  final String driverName;
  final String vehicleName;
  final String plateNumber;
  final bool isLeader;
}

class ProposalPackage {
  const ProposalPackage({required this.id, required this.name});
  factory ProposalPackage.fromJson(Map<String, dynamic> json) =>
      ProposalPackage(
        id: (json['id'] as num?)?.toInt() ?? 0,
        name: json['name']?.toString() ?? '',
      );
  final int id;
  final String name;
}

class ProposalVehicle {
  const ProposalVehicle({
    required this.id,
    required this.name,
    required this.plateNumber,
    required this.status,
    required this.verificationStatus,
  });

  factory ProposalVehicle.fromJson(Map<String, dynamic> json) =>
      ProposalVehicle(
        id: (json['id'] as num?)?.toInt() ?? 0,
        name: json['name']?.toString() ?? 'Kendaraan',
        plateNumber: json['plate_number']?.toString() ?? '-',
        status: json['status']?.toString() ?? 'unknown',
        verificationStatus:
            json['verification_status']?.toString() ?? 'unknown',
      );

  final int id;
  final String name;
  final String plateNumber;
  final String status;
  final String verificationStatus;

  bool get isEligible =>
      status == 'available' && verificationStatus == 'approved';
}

Map<String, dynamic> _map(Object? value) =>
    value is Map ? Map<String, dynamic>.from(value) : <String, dynamic>{};
