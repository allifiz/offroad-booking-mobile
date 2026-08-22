import 'dart:typed_data';

import 'package:api_client/api_client.dart';

class RegistrationFile {
  const RegistrationFile({required this.bytes, required this.fileName});

  final Uint8List bytes;
  final String fileName;
}

class RegistrationDocument {
  const RegistrationDocument({
    required this.type,
    required this.file,
    required this.documentNumber,
    this.expiresAt,
  });

  final String type;
  final RegistrationFile file;
  final String documentNumber;
  final String? expiresAt;
}

class DriverRegistrationData {
  const DriverRegistrationData({
    required this.name,
    required this.email,
    required this.phone,
    required this.password,
    required this.passwordConfirmation,
    required this.identityNumber,
    required this.licenseNumber,
    required this.address,
    required this.dateOfBirth,
    required this.profilePhoto,
    required this.driverDocuments,
    required this.vehicleName,
    required this.plateNumber,
    required this.vehicleBrand,
    required this.vehicleModel,
    required this.vehicleYear,
    required this.vehicleCapacity,
    required this.vehicleNotes,
    required this.vehicleDocuments,
    required this.vehiclePhotos,
  });

  final String name, email, phone, password, passwordConfirmation;
  final String identityNumber, licenseNumber, address, dateOfBirth;
  final RegistrationFile profilePhoto;
  final List<RegistrationDocument> driverDocuments;
  final String vehicleName, plateNumber, vehicleBrand, vehicleModel;
  final String vehicleYear, vehicleCapacity, vehicleNotes;
  final List<RegistrationDocument> vehicleDocuments;
  final List<RegistrationFile> vehiclePhotos;
}

abstract interface class DriverRegistrationRepository {
  Future<void> register(DriverRegistrationData data);
}

class ApiDriverRegistrationRepository implements DriverRegistrationRepository {
  const ApiDriverRegistrationRepository(this._api);
  final ApiClient _api;

  @override
  Future<void> register(DriverRegistrationData data) async {
    final fields = <String, dynamic>{
      'name': data.name,
      'email': data.email,
      'phone': data.phone,
      'password': data.password,
      'password_confirmation': data.passwordConfirmation,
      'identity_number': data.identityNumber,
      'license_number': data.licenseNumber,
      'address': data.address,
      'date_of_birth': data.dateOfBirth,
      'vehicle[name]': data.vehicleName,
      'vehicle[plate_number]': data.plateNumber,
      'vehicle[brand]': data.vehicleBrand,
      'vehicle[model]': data.vehicleModel,
      'vehicle[year]': data.vehicleYear,
      'vehicle[capacity]': data.vehicleCapacity,
      'vehicle[notes]': data.vehicleNotes,
    };
    final files = <String, ApiUpload>{
      'profile_photo': _upload(data.profilePhoto),
    };
    for (var i = 0; i < data.driverDocuments.length; i++) {
      final document = data.driverDocuments[i];
      fields['driver_documents[$i][type]'] = document.type;
      fields['driver_documents[$i][document_number]'] = document.documentNumber;
      if (document.expiresAt?.isNotEmpty == true) {
        fields['driver_documents[$i][expires_at]'] = document.expiresAt;
      }
      files['driver_documents[$i][file]'] = _upload(document.file);
    }
    for (var i = 0; i < data.vehicleDocuments.length; i++) {
      final document = data.vehicleDocuments[i];
      fields['vehicle_documents[$i][type]'] = document.type;
      fields['vehicle_documents[$i][document_number]'] =
          document.documentNumber;
      if (document.expiresAt?.isNotEmpty == true) {
        fields['vehicle_documents[$i][expires_at]'] = document.expiresAt;
      }
      files['vehicle_documents[$i][file]'] = _upload(document.file);
    }
    for (var i = 0; i < data.vehiclePhotos.length; i++) {
      files['vehicle_photos[$i]'] = _upload(data.vehiclePhotos[i]);
    }
    await _api.postMultipart('/driver/register', fields: fields, files: files);
  }

  ApiUpload _upload(RegistrationFile file) =>
      ApiUpload(bytes: file.bytes, fileName: file.fileName);
}
