import 'package:api_client/api_client.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'driver_registration_repository.dart';

final driverRegistrationRepositoryProvider = Provider<
  DriverRegistrationRepository
>(
  (_) => throw UnimplementedError('Registration repository must be overridden'),
);

class DriverRegistrationPage extends ConsumerStatefulWidget {
  const DriverRegistrationPage({super.key});

  @override
  ConsumerState<DriverRegistrationPage> createState() =>
      _DriverRegistrationPageState();
}

class _DriverRegistrationPageState
    extends ConsumerState<DriverRegistrationPage> {
  final _formKey = GlobalKey<FormState>();
  final _controllers = List.generate(17, (_) => TextEditingController());
  RegistrationFile? _profilePhoto;
  final _driverDocs = <RegistrationFile?>[null, null];
  final _vehicleDocs = <RegistrationFile?>[null];
  final _vehiclePhotos = <RegistrationFile?>[null];
  bool _saving = false;

  @override
  void dispose() {
    for (final controller in _controllers) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Daftar sebagai driver')),
    body: Form(
      key: _formKey,
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Text(
            'Data akun',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          _field(0, 'Nama lengkap'),
          _field(1, 'Email'),
          _field(2, 'Nomor telepon'),
          _field(3, 'Password', obscure: true),
          _field(4, 'Konfirmasi password', obscure: true),
          const SizedBox(height: 16),
          const Text(
            'Identitas driver',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          _field(5, 'Nomor identitas'),
          _field(6, 'Nomor SIM'),
          _field(7, 'Alamat', lines: 2),
          _field(8, 'Tanggal lahir (YYYY-MM-DD)'),
          _fileTile('Foto profil', _profilePhoto, () async {
            final file = await _pick(const ['jpg', 'jpeg', 'png']);
            if (file != null) setState(() => _profilePhoto = file);
          }),
          const SizedBox(height: 12),
          const Text(
            'Dokumen driver (minimal 2)',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          for (var i = 0; i < _driverDocs.length; i++)
            _fileTile('Dokumen driver ${i + 1}', _driverDocs[i], () async {
              final file = await _pick(const ['jpg', 'jpeg', 'png', 'pdf']);
              if (file != null) setState(() => _driverDocs[i] = file);
            }),
          const SizedBox(height: 12),
          const Text(
            'Kendaraan',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          _field(9, 'Nama kendaraan'),
          _field(10, 'Nomor polisi'),
          _field(11, 'Merek'),
          _field(12, 'Model'),
          _field(13, 'Tahun'),
          _field(14, 'Kapasitas penumpang'),
          _field(15, 'Catatan kendaraan', lines: 2),
          _fileTile('Dokumen kendaraan', _vehicleDocs.first, () async {
            final file = await _pick(const ['jpg', 'jpeg', 'png', 'pdf']);
            if (file != null) setState(() => _vehicleDocs[0] = file);
          }),
          _fileTile('Foto kendaraan', _vehiclePhotos.first, () async {
            final file = await _pick(const ['jpg', 'jpeg', 'png']);
            if (file != null) setState(() => _vehiclePhotos[0] = file);
          }),
          const SizedBox(height: 24),
          FilledButton(
            onPressed: _saving ? null : _submit,
            child:
                _saving
                    ? const SizedBox.square(
                      dimension: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                    : const Text('Kirim registrasi'),
          ),
        ],
      ),
    ),
  );

  Widget _field(
    int index,
    String label, {
    bool obscure = false,
    int lines = 1,
  }) => Padding(
    padding: const EdgeInsets.only(top: 10),
    child: TextFormField(
      controller: _controllers[index],
      obscureText: obscure,
      minLines: lines,
      maxLines: obscure ? 1 : lines,
      decoration: InputDecoration(labelText: label),
      validator:
          (value) =>
              value == null || value.trim().isEmpty
                  ? '$label wajib diisi.'
                  : null,
    ),
  );

  Widget _fileTile(String label, RegistrationFile? file, VoidCallback onPick) =>
      ListTile(
        contentPadding: EdgeInsets.zero,
        title: Text(label),
        subtitle: Text(file?.fileName ?? 'Belum dipilih'),
        trailing: OutlinedButton(onPressed: onPick, child: const Text('Pilih')),
      );

  Future<RegistrationFile?> _pick(List<String> extensions) async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: extensions,
      withData: true,
    );
    final picked = result?.files.single;
    final bytes = picked?.bytes;
    if (picked == null || bytes == null) return null;
    return RegistrationFile(bytes: bytes, fileName: picked.name);
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate() ||
        _profilePhoto == null ||
        _driverDocs.any((file) => file == null) ||
        _vehicleDocs.first == null ||
        _vehiclePhotos.first == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Lengkapi semua file wajib sebelum mengirim.'),
        ),
      );
      return;
    }
    setState(() => _saving = true);
    try {
      await ref
          .read(driverRegistrationRepositoryProvider)
          .register(
            DriverRegistrationData(
              name: _controllers[0].text.trim(),
              email: _controllers[1].text.trim(),
              phone: _controllers[2].text.trim(),
              password: _controllers[3].text,
              passwordConfirmation: _controllers[4].text,
              identityNumber: _controllers[5].text.trim(),
              licenseNumber: _controllers[6].text.trim(),
              address: _controllers[7].text.trim(),
              dateOfBirth: _controllers[8].text.trim(),
              profilePhoto: _profilePhoto!,
              driverDocuments: [
                (type: 'ktp', file: _driverDocs[0]!),
                (type: 'sim', file: _driverDocs[1]!),
              ],
              vehicleName: _controllers[9].text.trim(),
              plateNumber: _controllers[10].text.trim(),
              vehicleBrand: _controllers[11].text.trim(),
              vehicleModel: _controllers[12].text.trim(),
              vehicleYear: _controllers[13].text.trim(),
              vehicleCapacity: _controllers[14].text.trim(),
              vehicleNotes: _controllers[15].text.trim(),
              vehicleDocuments: [(type: 'stnk', file: _vehicleDocs.first!)],
              vehiclePhotos: [_vehiclePhotos.first!],
            ),
          );
      if (mounted) {
        await showDialog<void>(
          context: context,
          builder:
              (_) => const AlertDialog(
                title: Text('Registrasi terkirim'),
                content: Text('Data menunggu verifikasi admin.'),
              ),
        );
        if (mounted) Navigator.pop(context);
      }
    } catch (error) {
      if (mounted) {
        final message =
            error is ApiException ? error.message : 'Registrasi gagal.';
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(message)));
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }
}
