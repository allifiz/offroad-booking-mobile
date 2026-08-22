import 'package:api_client/api_client.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../driver_design.dart';
import '../driver_ui.dart';
import 'driver_registration_repository.dart';

final driverRegistrationRepositoryProvider = Provider<
  DriverRegistrationRepository
>(
  (_) => throw UnimplementedError('Registration repository must be overridden'),
);

class _ProgressHeader extends StatelessWidget {
  const _ProgressHeader({
    required this.currentStep,
    required this.onBackToStep,
  });

  final int currentStep;
  final ValueChanged<int> onBackToStep;

  @override
  Widget build(BuildContext context) => Row(
    children: List.generate(4, (index) {
      const labels = [
        'Data akun',
        'Identitas driver',
        'Dokumen driver',
        'Kendaraan awal',
      ];
      final active = index <= currentStep;
      final complete = index < currentStep;
      return Expanded(
        child: Padding(
          padding: EdgeInsets.only(right: index == 3 ? 0 : 7),
          child: InkWell(
            onTap: complete ? () => onBackToStep(index) : null,
            borderRadius: BorderRadius.circular(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  height: 5,
                  decoration: BoxDecoration(
                    color:
                        active ? DriverPalette.primary : DriverPalette.border,
                    borderRadius: BorderRadius.circular(99),
                  ),
                ),
                const SizedBox(height: 7),
                Text(
                  labels[index],
                  maxLines: 2,
                  style: TextStyle(
                    color: active ? DriverPalette.primary : DriverPalette.muted,
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }),
  );
}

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
  int _currentStep = 0;
  DateTime? _dateOfBirth;
  DateTime? _licenseExpiry;
  DateTime? _stnkExpiry;
  bool _showPassword = false;
  bool _showPasswordConfirmation = false;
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
        padding: const EdgeInsets.fromLTRB(20, 6, 20, 36),
        children: [
          const DriverPageIntro(
            eyebrow: 'Onboarding driver',
            title: 'Bangun profil operasional',
            subtitle:
                'Lengkapi empat tahap berikut. Data kamu tetap tersimpan saat kembali ke tahap sebelumnya.',
          ),
          const SizedBox(height: 22),
          _ProgressHeader(
            currentStep: _currentStep,
            onBackToStep: (step) {
              if (step < _currentStep) setState(() => _currentStep = step);
            },
          ),
          const SizedBox(height: 18),
          DriverSurface(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    DriverIconBadge(_stepIcon(_currentStep)),
                    const SizedBox(width: 13),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _stepTitle(_currentStep),
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            _stepSubtitle(_currentStep),
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                    Text(
                      '${_currentStep + 1}/4',
                      style: const TextStyle(
                        color: DriverPalette.primary,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 220),
                  child: KeyedSubtree(
                    key: ValueKey(_currentStep),
                    child: _stepContent(),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              if (_currentStep > 0) ...[
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed:
                        _saving ? null : () => setState(() => _currentStep--),
                    icon: const Icon(Icons.arrow_back_rounded),
                    label: const Text('Kembali'),
                  ),
                ),
                const SizedBox(width: 10),
              ],
              Expanded(
                flex: _currentStep > 0 ? 1 : 2,
                child: FilledButton.icon(
                  onPressed: _saving ? null : _continue,
                  icon:
                      _saving
                          ? const SizedBox.square(
                            dimension: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                          : Icon(
                            _currentStep == 3
                                ? Icons.send_rounded
                                : Icons.arrow_forward_rounded,
                          ),
                  label: Text(
                    _currentStep == 3 ? 'Kirim registrasi' : 'Lanjutkan',
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    ),
  );

  Widget _stepContent() => switch (_currentStep) {
    0 => Column(
      children: [
        _field(0, 'Nama lengkap'),
        _field(1, 'Email', keyboardType: TextInputType.emailAddress),
        _field(2, 'Nomor telepon', keyboardType: TextInputType.phone),
        _field(
          3,
          'Password',
          obscure: !_showPassword,
          suffix: IconButton(
            onPressed: () => setState(() => _showPassword = !_showPassword),
            icon: Icon(_showPassword ? Icons.visibility_off : Icons.visibility),
          ),
        ),
        _field(
          4,
          'Konfirmasi password',
          obscure: !_showPasswordConfirmation,
          suffix: IconButton(
            onPressed:
                () => setState(
                  () => _showPasswordConfirmation = !_showPasswordConfirmation,
                ),
            icon: Icon(
              _showPasswordConfirmation
                  ? Icons.visibility_off
                  : Icons.visibility,
            ),
          ),
        ),
      ],
    ),
    1 => Column(
      children: [
        _field(5, 'Nomor KTP/NIK'),
        _field(6, 'Nomor SIM'),
        _field(7, 'Alamat', lines: 3),
        _dateTile(
          label: 'Tanggal lahir',
          value: _dateOfBirth,
          onTap: _pickBirthDate,
        ),
        _fileTile('Foto profil', _profilePhoto, () async {
          final file = await _pick(const ['jpg', 'jpeg', 'png']);
          if (file != null) setState(() => _profilePhoto = file);
        }),
      ],
    ),
    2 => Column(
      children: [
        _readonlyDocumentNumber('Nomor KTP', _controllers[5].text),
        _fileTile('File KTP', _driverDocs[0], () async {
          final file = await _pick(const ['jpg', 'jpeg', 'png', 'pdf']);
          if (file != null) setState(() => _driverDocs[0] = file);
        }),
        const SizedBox(height: 12),
        _readonlyDocumentNumber('Nomor SIM', _controllers[6].text),
        _dateTile(
          label: 'Masa berlaku SIM',
          value: _licenseExpiry,
          onTap: () => _pickExpiry(isLicense: true),
        ),
        _fileTile('File SIM', _driverDocs[1], () async {
          final file = await _pick(const ['jpg', 'jpeg', 'png', 'pdf']);
          if (file != null) setState(() => _driverDocs[1] = file);
        }),
      ],
    ),
    _ => Column(
      children: [
        _field(9, 'Nama kendaraan'),
        _field(10, 'Nomor polisi'),
        _field(11, 'Merek', required: false),
        _field(12, 'Model', required: false),
        _field(
          13,
          'Tahun',
          required: false,
          keyboardType: TextInputType.number,
        ),
        _field(14, 'Kapasitas penumpang', keyboardType: TextInputType.number),
        _field(15, 'Catatan kendaraan', required: false, lines: 3),
        _field(16, 'Nomor STNK'),
        _dateTile(
          label: 'Masa berlaku STNK',
          value: _stnkExpiry,
          onTap: () => _pickExpiry(isLicense: false),
        ),
        _fileTile('File STNK', _vehicleDocs.first, () async {
          final file = await _pick(const ['jpg', 'jpeg', 'png', 'pdf']);
          if (file != null) setState(() => _vehicleDocs[0] = file);
        }),
        _fileTile('Foto kendaraan', _vehiclePhotos.first, () async {
          final file = await _pick(const ['jpg', 'jpeg', 'png']);
          if (file != null) setState(() => _vehiclePhotos[0] = file);
        }),
      ],
    ),
  };

  String _stepTitle(int step) =>
      const [
        'Data akun',
        'Identitas driver',
        'Dokumen driver',
        'Kendaraan awal',
      ][step];
  String _stepSubtitle(int step) =>
      const [
        'Informasi masuk dan kontak',
        'KTP dan data pribadi',
        'KTP dan SIM yang terbaca jelas',
        'Data kendaraan, STNK, dan foto',
      ][step];
  IconData _stepIcon(int step) =>
      const [
        Icons.person_outline_rounded,
        Icons.badge_outlined,
        Icons.folder_copy_outlined,
        Icons.directions_car_outlined,
      ][step];

  Widget _field(
    int index,
    String label, {
    bool obscure = false,
    int lines = 1,
    bool required = true,
    TextInputType? keyboardType,
    Widget? suffix,
  }) => Padding(
    padding: const EdgeInsets.only(top: 10),
    child: TextFormField(
      controller: _controllers[index],
      obscureText: obscure,
      minLines: lines,
      maxLines: obscure ? 1 : lines,
      keyboardType: keyboardType,
      decoration: InputDecoration(labelText: label, suffixIcon: suffix),
      validator:
          (value) =>
              required && (value == null || value.trim().isEmpty)
                  ? '$label wajib diisi.'
                  : null,
    ),
  );

  Widget _readonlyDocumentNumber(String label, String value) => Container(
    width: double.infinity,
    margin: const EdgeInsets.only(top: 10),
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(
      color: DriverDesign.surface,
      borderRadius: BorderRadius.circular(14),
      border: Border.all(color: DriverDesign.border),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(color: DriverDesign.muted, fontSize: 12),
        ),
        const SizedBox(height: 3),
        Text(value, style: const TextStyle(fontWeight: FontWeight.w800)),
      ],
    ),
  );

  Widget _dateTile({
    required String label,
    required DateTime? value,
    required VoidCallback onTap,
  }) => Padding(
    padding: const EdgeInsets.only(top: 10),
    child: OutlinedButton.icon(
      onPressed: onTap,
      icon: const Icon(Icons.calendar_month_outlined),
      label: Align(
        alignment: Alignment.centerLeft,
        child: Text(value == null ? 'Pilih $label' : '$label: ${_date(value)}'),
      ),
    ),
  );

  Widget _fileTile(
    String label,
    RegistrationFile? file,
    VoidCallback onPick,
  ) => Container(
    margin: const EdgeInsets.only(top: 10),
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(
      color: Colors.white,
      border: Border.all(color: DriverDesign.border),
      borderRadius: BorderRadius.circular(16),
    ),
    child: Row(
      children: [
        DriverIconBadge(
          file == null ? Icons.upload_file_outlined : Icons.check_rounded,
          color: file == null ? DriverPalette.primary : DriverPalette.success,
          backgroundColor:
              file == null ? DriverPalette.sky : DriverPalette.successSoft,
          size: 40,
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: const TextStyle(fontWeight: FontWeight.w800)),
              Text(
                file?.fileName ?? 'Belum dipilih',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: DriverDesign.muted, fontSize: 12),
              ),
            ],
          ),
        ),
        TextButton(
          onPressed: onPick,
          child: Text(file == null ? 'Pilih' : 'Ganti'),
        ),
      ],
    ),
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

  Future<void> _continue() async {
    if (!_validateCurrentStep()) return;
    if (_currentStep < 3) {
      setState(() => _currentStep++);
      return;
    }
    await _submit();
  }

  bool _validateCurrentStep() {
    String? message;
    bool missing(Iterable<int> indexes) =>
        indexes.any((index) => _controllers[index].text.trim().isEmpty);

    switch (_currentStep) {
      case 0:
        if (missing([0, 1, 2, 3, 4])) {
          message = 'Lengkapi seluruh data akun.';
        } else if (!_controllers[1].text.contains('@')) {
          message = 'Masukkan alamat email yang valid.';
        } else if (_controllers[3].text.length < 8) {
          message = 'Password minimal 8 karakter.';
        } else if (_controllers[3].text != _controllers[4].text) {
          message = 'Konfirmasi password tidak sama.';
        }
      case 1:
        if (missing([5, 6, 7]) ||
            _dateOfBirth == null ||
            _profilePhoto == null) {
          message = 'Lengkapi identitas, tanggal lahir, dan foto profil.';
        }
      case 2:
        if (_driverDocs.any((file) => file == null) || _licenseExpiry == null) {
          message = 'Unggah KTP dan SIM serta pilih masa berlaku SIM.';
        }
      case 3:
        if (missing([9, 10, 14, 16]) ||
            _stnkExpiry == null ||
            _vehicleDocs.first == null ||
            _vehiclePhotos.first == null) {
          message = 'Lengkapi data wajib kendaraan, STNK, dan foto.';
        } else {
          final capacity = int.tryParse(_controllers[14].text.trim());
          final year = int.tryParse(_controllers[13].text.trim());
          if (capacity == null || capacity < 1 || capacity > 20) {
            message = 'Kapasitas penumpang harus antara 1 sampai 20.';
          } else if (_controllers[13].text.trim().isNotEmpty &&
              (year == null || year < 1950 || year > DateTime.now().year + 1)) {
            message = 'Tahun kendaraan tidak valid.';
          }
        }
    }
    if (message == null) return true;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
    return false;
  }

  Future<void> _pickBirthDate() async {
    final now = DateTime.now();
    final latest = DateTime(now.year - 18, now.month, now.day);
    final value = await showDatePicker(
      context: context,
      firstDate: DateTime(1940),
      lastDate: latest,
      initialDate: _dateOfBirth ?? DateTime(now.year - 25),
    );
    if (value != null) setState(() => _dateOfBirth = value);
  }

  Future<void> _pickExpiry({required bool isLicense}) async {
    final now = DateTime.now();
    final first = DateTime(now.year, now.month, now.day + 1);
    final value = await showDatePicker(
      context: context,
      firstDate: first,
      lastDate: DateTime(now.year + 20),
      initialDate:
          (isLicense ? _licenseExpiry : _stnkExpiry) ??
          DateTime(now.year + 1, now.month, now.day),
    );
    if (value != null) {
      setState(() {
        if (isLicense) {
          _licenseExpiry = value;
        } else {
          _stnkExpiry = value;
        }
      });
    }
  }

  String _date(DateTime value) =>
      '${value.day.toString().padLeft(2, '0')}/'
      '${value.month.toString().padLeft(2, '0')}/${value.year}';

  String _apiDate(DateTime value) => value.toIso8601String().split('T').first;

  Future<void> _submit() async {
    if (_saving) return;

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
              dateOfBirth: _apiDate(_dateOfBirth!),
              profilePhoto: _profilePhoto!,
              driverDocuments: [
                RegistrationDocument(
                  type: 'ktp',
                  file: _driverDocs[0]!,
                  documentNumber: _controllers[5].text.trim(),
                ),
                RegistrationDocument(
                  type: 'sim',
                  file: _driverDocs[1]!,
                  documentNumber: _controllers[6].text.trim(),
                  expiresAt: _apiDate(_licenseExpiry!),
                ),
              ],
              vehicleName: _controllers[9].text.trim(),
              plateNumber: _controllers[10].text.trim(),
              vehicleBrand: _controllers[11].text.trim(),
              vehicleModel: _controllers[12].text.trim(),
              vehicleYear: _controllers[13].text.trim(),
              vehicleCapacity: _controllers[14].text.trim(),
              vehicleNotes: _controllers[15].text.trim(),
              vehicleDocuments: [
                RegistrationDocument(
                  type: 'stnk',
                  file: _vehicleDocs.first!,
                  documentNumber: _controllers[16].text.trim(),
                  expiresAt: _apiDate(_stnkExpiry!),
                ),
              ],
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
