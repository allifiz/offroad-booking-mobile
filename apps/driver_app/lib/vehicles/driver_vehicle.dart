class VerificationDocument {
  const VerificationDocument({
    required this.id,
    required this.type,
    required this.filePath,
    this.fileUrl,
    required this.documentNumber,
    required this.expiresAt,
    required this.verificationStatus,
    required this.rejectionReason,
  });

  factory VerificationDocument.fromJson(Map<String, dynamic> json) =>
      VerificationDocument(
        id: _int(json['id']),
        type: json['type']?.toString() ?? 'document',
        filePath: json['file_path']?.toString() ?? '',
        fileUrl: json['file_url']?.toString(),
        documentNumber: json['document_number']?.toString(),
        expiresAt: DateTime.tryParse(json['expires_at']?.toString() ?? ''),
        verificationStatus:
            json['verification_status']?.toString() ?? 'pending',
        rejectionReason: json['rejection_reason']?.toString(),
      );

  final int id;
  final String type;
  final String filePath;
  final String? fileUrl;
  final String? documentNumber;
  final DateTime? expiresAt;
  final String verificationStatus;
  final String? rejectionReason;
}

class VehiclePhoto {
  const VehiclePhoto({
    required this.id,
    required this.type,
    required this.filePath,
    required this.sortOrder,
  });

  factory VehiclePhoto.fromJson(Map<String, dynamic> json) => VehiclePhoto(
    id: _int(json['id']),
    type: json['type']?.toString() ?? 'other',
    filePath: json['file_path']?.toString() ?? '',
    sortOrder: _int(json['sort_order']),
  );

  final int id;
  final String type;
  final String filePath;
  final int sortOrder;
}

class DriverVehicle {
  const DriverVehicle({
    required this.id,
    required this.name,
    required this.plateNumber,
    required this.brand,
    required this.model,
    required this.year,
    required this.capacity,
    required this.status,
    required this.verificationStatus,
    required this.rejectionReason,
    required this.notes,
    required this.documents,
    required this.photos,
  });

  factory DriverVehicle.fromJson(Map<String, dynamic> json) => DriverVehicle(
    id: _int(json['id']),
    name: json['name']?.toString() ?? '',
    plateNumber: json['plate_number']?.toString() ?? '',
    brand: json['brand']?.toString(),
    model: json['model']?.toString(),
    year: json['year'] == null ? null : _int(json['year']),
    capacity: _int(json['capacity']),
    status: json['status']?.toString() ?? 'unavailable',
    verificationStatus: json['verification_status']?.toString() ?? 'pending',
    rejectionReason: json['rejection_reason']?.toString(),
    notes: json['notes']?.toString(),
    documents:
        (json['documents'] as List? ?? const [])
            .map((item) => VerificationDocument.fromJson(_map(item)))
            .toList(),
    photos:
        (json['photos'] as List? ?? const [])
            .map((item) => VehiclePhoto.fromJson(_map(item)))
            .toList(),
  );

  final int id;
  final String name;
  final String plateNumber;
  final String? brand;
  final String? model;
  final int? year;
  final int capacity;
  final String status;
  final String verificationStatus;
  final String? rejectionReason;
  final String? notes;
  final List<VerificationDocument> documents;
  final List<VehiclePhoto> photos;
}

class VehicleInput {
  const VehicleInput({
    required this.name,
    required this.plateNumber,
    required this.brand,
    required this.model,
    required this.year,
    required this.capacity,
    required this.notes,
  });

  final String name;
  final String plateNumber;
  final String? brand;
  final String? model;
  final int? year;
  final int capacity;
  final String? notes;

  Map<String, dynamic> toJson() => {
    'name': name,
    'plate_number': plateNumber,
    'brand': brand,
    'model': model,
    'year': year,
    'capacity': capacity,
    'notes': notes,
  };
}

Map<String, dynamic> _map(Object? value) =>
    value is Map ? Map<String, dynamic>.from(value) : {};

int _int(Object? value) =>
    value is num ? value.toInt() : int.tryParse('$value') ?? 0;
