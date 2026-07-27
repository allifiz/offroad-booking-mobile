import 'dart:typed_data';

import 'package:api_client/api_client.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../driver_design.dart';
import 'driver_vehicle.dart';
import 'vehicle_repository.dart';

final vehicleRepositoryProvider = Provider<VehicleRepository>(
  (_) => throw UnimplementedError('VehicleRepository must be overridden'),
);

class VehicleListPage extends ConsumerStatefulWidget {
  const VehicleListPage({super.key});

  @override
  ConsumerState<VehicleListPage> createState() => _VehicleListPageState();
}

class _VehicleListPageState extends ConsumerState<VehicleListPage> {
  bool _loading = true;
  Object? _error;
  List<DriverVehicle> _vehicles = const [];
  List<VerificationDocument> _driverDocuments = const [];

  @override
  void initState() {
    super.initState();
    Future.microtask(_refresh);
  }

  Future<void> _refresh() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final repository = ref.read(vehicleRepositoryProvider);
      final results = await Future.wait([
        repository.list(),
        repository.driverDocuments(),
      ]);
      if (!mounted) return;
      setState(() {
        _vehicles = results[0] as List<DriverVehicle>;
        _driverDocuments = results[1] as List<VerificationDocument>;
      });
    } catch (error) {
      if (mounted) setState(() => _error = error);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: DriverDesign.surface,
    appBar: AppBar(
      title: const Text('Kendaraan & Dokumen'),
      backgroundColor: DriverDesign.surface,
    ),
    floatingActionButton: FloatingActionButton.extended(
      onPressed: _openCreate,
      icon: const Icon(Icons.add),
      label: const Text('Tambah kendaraan'),
    ),
    body:
        _loading && _vehicles.isEmpty
            ? const Center(child: CircularProgressIndicator())
            : _error != null && _vehicles.isEmpty
            ? _ErrorState(error: _error!, onRetry: _refresh)
            : RefreshIndicator(
              onRefresh: _refresh,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 100),
                children: [
                  const _SectionTitle('Dokumen driver'),
                  if (_driverDocuments.isEmpty)
                    const _EmptyCard(
                      'Belum ada dokumen driver pribadi. Dokumen kendaraan '
                      'ditampilkan pada masing-masing kendaraan di bawah.',
                    )
                  else
                    ..._driverDocuments.map(
                      (document) => _DocumentTile(
                        document: document,
                        onReupload:
                            document.verificationStatus == 'rejected'
                                ? () => _reuploadDriverDocument(document)
                                : null,
                      ),
                    ),
                  const SizedBox(height: 26),
                  const _SectionTitle('Kendaraan saya'),
                  if (_vehicles.isEmpty)
                    const _EmptyCard(
                      'Belum ada kendaraan. Tambahkan kendaraan untuk '
                      'memulai proses verifikasi.',
                    )
                  else
                    ..._vehicles.map(
                      (vehicle) => _VehicleCard(
                        vehicle: vehicle,
                        onTap: () => _openDetail(vehicle.id),
                      ),
                    ),
                ],
              ),
            ),
  );

  Future<void> _openCreate() async {
    final changed = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => const VehicleFormPage()),
    );
    if (changed == true) await _refresh();
  }

  Future<void> _openDetail(int id) async {
    final changed = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => VehicleDetailPage(vehicleId: id)),
    );
    if (changed == true) await _refresh();
  }

  Future<void> _reuploadDriverDocument(VerificationDocument document) async {
    final file = await _pickFile();
    if (file == null) return;
    await _runUpload(
      () => ref
          .read(vehicleRepositoryProvider)
          .reuploadDriverDocument(
            documentId: document.id,
            bytes: file.bytes,
            fileName: file.name,
          ),
      'Dokumen driver berhasil diunggah ulang.',
    );
  }

  Future<void> _runUpload(
    Future<void> Function() action,
    String success,
  ) async {
    try {
      await action();
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(success)));
      await _refresh();
    } catch (error) {
      if (mounted) _showError(context, error);
    }
  }
}

class VehicleFormPage extends ConsumerStatefulWidget {
  const VehicleFormPage({this.vehicle, super.key});
  final DriverVehicle? vehicle;

  @override
  ConsumerState<VehicleFormPage> createState() => _VehicleFormPageState();
}

class _VehicleFormPageState extends ConsumerState<VehicleFormPage> {
  final _key = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _plate;
  late final TextEditingController _brand;
  late final TextEditingController _model;
  late final TextEditingController _year;
  late final TextEditingController _capacity;
  late final TextEditingController _notes;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final vehicle = widget.vehicle;
    _name = TextEditingController(text: vehicle?.name);
    _plate = TextEditingController(text: vehicle?.plateNumber);
    _brand = TextEditingController(text: vehicle?.brand);
    _model = TextEditingController(text: vehicle?.model);
    _year = TextEditingController(text: vehicle?.year?.toString());
    _capacity = TextEditingController(
      text: vehicle?.capacity.toString() ?? '1',
    );
    _notes = TextEditingController(text: vehicle?.notes);
  }

  @override
  void dispose() {
    for (final controller in [
      _name,
      _plate,
      _brand,
      _model,
      _year,
      _capacity,
      _notes,
    ]) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(
        widget.vehicle == null ? 'Tambah Kendaraan' : 'Edit Kendaraan',
      ),
    ),
    body: Form(
      key: _key,
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Text(
            'Lengkapi Data Di bawah ini',
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 20),
          _field(_name, 'Nama kendaraan', required: true),
          _field(
            _plate,
            'Nomor polisi',
            required: true,
            capitalization: TextCapitalization.characters,
          ),
          _field(_brand, 'Merek'),
          _field(_model, 'Model'),
          _field(_year, 'Tahun', number: true),
          _field(
            _capacity,
            'Kapasitas penumpang',
            required: true,
            number: true,
          ),
          _field(_notes, 'Deskripsi / catatan', lines: 4),
          const SizedBox(height: 10),
          FilledButton(
            onPressed: _saving ? null : _save,
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(52),
              backgroundColor: DriverDesign.primary,
            ),
            child:
                _saving
                    ? const CircularProgressIndicator(color: Colors.white)
                    : Text(
                      widget.vehicle == null
                          ? 'Simpan kendaraan'
                          : 'Simpan perubahan',
                    ),
          ),
          const SizedBox(height: 10),
          const Text(
            'Perubahan data utama akan mengembalikan kendaraan ke status '
            'menunggu verifikasi.',
            style: TextStyle(color: DriverDesign.muted),
          ),
        ],
      ),
    ),
  );

  Widget _field(
    TextEditingController controller,
    String label, {
    bool required = false,
    bool number = false,
    int lines = 1,
    TextCapitalization capitalization = TextCapitalization.words,
  }) => Padding(
    padding: const EdgeInsets.only(bottom: 14),
    child: TextFormField(
      controller: controller,
      keyboardType: number ? TextInputType.number : null,
      textCapitalization: capitalization,
      maxLines: lines,
      decoration: InputDecoration(
        labelText: label,
        border: const OutlineInputBorder(),
      ),
      validator:
          required
              ? (value) =>
                  value == null || value.trim().isEmpty
                      ? '$label wajib diisi.'
                      : null
              : null,
    ),
  );

  Future<void> _save() async {
    if (!_key.currentState!.validate()) return;
    final capacity = int.tryParse(_capacity.text);
    if (capacity == null || capacity < 1) {
      _showError(context, 'Kapasitas harus berupa angka minimal 1.');
      return;
    }
    final input = VehicleInput(
      name: _name.text.trim(),
      plateNumber: _plate.text.trim().toUpperCase(),
      brand: _nullable(_brand.text),
      model: _nullable(_model.text),
      year: int.tryParse(_year.text),
      capacity: capacity,
      notes: _nullable(_notes.text),
    );
    setState(() => _saving = true);
    try {
      final repository = ref.read(vehicleRepositoryProvider);
      if (widget.vehicle == null) {
        await repository.create(input);
      } else {
        await repository.update(widget.vehicle!.id, input);
      }
      if (mounted) Navigator.pop(context, true);
    } catch (error) {
      if (mounted) _showError(context, error);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }
}

class VehicleDetailPage extends ConsumerStatefulWidget {
  const VehicleDetailPage({required this.vehicleId, super.key});
  final int vehicleId;

  @override
  ConsumerState<VehicleDetailPage> createState() => _VehicleDetailPageState();
}

class _VehicleDetailPageState extends ConsumerState<VehicleDetailPage> {
  DriverVehicle? _vehicle;
  Object? _error;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    Future.microtask(_load);
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final vehicle = await ref
          .read(vehicleRepositoryProvider)
          .show(widget.vehicleId);
      if (mounted) setState(() => _vehicle = vehicle);
    } catch (error) {
      if (mounted) setState(() => _error = error);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: DriverDesign.surface,
    appBar: AppBar(
      title: const Text('Detail Kendaraan'),
      backgroundColor: DriverDesign.surface,
      actions: [
        if (_vehicle != null)
          IconButton(
            tooltip: 'Edit',
            onPressed: _edit,
            icon: const Icon(Icons.edit_outlined),
          ),
        if (_vehicle != null)
          IconButton(
            tooltip: 'Hapus',
            onPressed: _delete,
            icon: const Icon(Icons.delete_outline),
          ),
      ],
    ),
    body:
        _loading && _vehicle == null
            ? const Center(child: CircularProgressIndicator())
            : _error != null && _vehicle == null
            ? _ErrorState(error: _error!, onRetry: _load)
            : RefreshIndicator(
              onRefresh: _load,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 40),
                children: [
                  _VehicleHeader(_vehicle!),
                  const SizedBox(height: 22),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: _uploadPhoto,
                          icon: const Icon(Icons.add_a_photo_outlined),
                          label: const Text('Tambah foto'),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: _uploadDocument,
                          icon: const Icon(Icons.upload_file_outlined),
                          label: const Text('Dokumen'),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  const _SectionTitle('Foto kendaraan'),
                  if (_vehicle!.photos.isEmpty)
                    const _EmptyCard('Belum ada foto kendaraan.')
                  else
                    ..._vehicle!.photos.asMap().entries.map(
                      (entry) => Card(
                        child: ListTile(
                          leading: const Icon(Icons.image_outlined),
                          title: Text(_typeLabel(entry.value.type)),
                          subtitle: Text('Urutan ${entry.value.sortOrder}'),
                          trailing: Wrap(
                            spacing: 0,
                            children: [
                              IconButton(
                                tooltip: 'Naikkan urutan',
                                onPressed:
                                    entry.key == 0
                                        ? null
                                        : () => _movePhoto(entry.key, -1),
                                icon: const Icon(Icons.arrow_upward),
                              ),
                              IconButton(
                                tooltip: 'Turunkan urutan',
                                onPressed:
                                    entry.key == _vehicle!.photos.length - 1
                                        ? null
                                        : () => _movePhoto(entry.key, 1),
                                icon: const Icon(Icons.arrow_downward),
                              ),
                              IconButton(
                                tooltip: 'Hapus foto',
                                onPressed: () => _deletePhoto(entry.value),
                                icon: const Icon(Icons.delete_outline),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  const SizedBox(height: 24),
                  const _SectionTitle('Dokumen kendaraan'),
                  if (_vehicle!.documents.isEmpty)
                    const _EmptyCard('Belum ada dokumen kendaraan.')
                  else
                    ..._vehicle!.documents.map(
                      (document) => _DocumentTile(
                        document: document,
                        onReupload:
                            document.verificationStatus == 'rejected'
                                ? () => _reuploadVehicleDocument(document)
                                : null,
                      ),
                    ),
                ],
              ),
            ),
  );

  Future<void> _edit() async {
    final changed = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => VehicleFormPage(vehicle: _vehicle)),
    );
    if (changed == true) await _load();
  }

  Future<void> _delete() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder:
          (context) => AlertDialog(
            title: const Text('Hapus kendaraan?'),
            content: const Text(
              'Kendaraan dengan assignment aktif tidak dapat dihapus.',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text('Batal'),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(context, true),
                child: const Text('Hapus'),
              ),
            ],
          ),
    );
    if (confirmed != true) return;
    try {
      await ref.read(vehicleRepositoryProvider).delete(widget.vehicleId);
      if (mounted) Navigator.pop(context, true);
    } catch (error) {
      if (mounted) _showError(context, error);
    }
  }

  Future<void> _uploadPhoto() async {
    final type = await _chooseType(context, const [
      'front',
      'back',
      'left',
      'right',
      'interior',
      'other',
    ], 'Pilih sisi foto');
    if (type == null) return;
    final file = await _pickFile(extensions: const ['jpg', 'jpeg', 'png']);
    if (file == null) return;
    await _upload(
      () => ref
          .read(vehicleRepositoryProvider)
          .uploadVehiclePhoto(
            vehicleId: widget.vehicleId,
            type: type,
            bytes: file.bytes,
            fileName: file.name,
          ),
      'Foto berhasil ditambahkan.',
    );
  }

  Future<void> _movePhoto(int index, int offset) async {
    final photos = [..._vehicle!.photos];
    final photo = photos.removeAt(index);
    photos.insert(index + offset, photo);
    try {
      await ref
          .read(vehicleRepositoryProvider)
          .reorderVehiclePhotos(
            widget.vehicleId,
            photos.map((item) => item.id).toList(),
          );
      await _load();
    } catch (error) {
      if (mounted) _showError(context, error);
    }
  }

  Future<void> _deletePhoto(VehiclePhoto photo) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder:
          (context) => AlertDialog(
            title: const Text('Hapus foto kendaraan?'),
            content: Text('Foto ${_typeLabel(photo.type)} akan dihapus.'),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text('Batal'),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(context, true),
                child: const Text('Hapus'),
              ),
            ],
          ),
    );
    if (confirmed != true) return;
    try {
      await ref
          .read(vehicleRepositoryProvider)
          .deleteVehiclePhoto(widget.vehicleId, photo.id);
      await _load();
    } catch (error) {
      if (mounted) _showError(context, error);
    }
  }

  Future<void> _uploadDocument() async {
    final type = await _chooseType(context, const [
      'stnk',
      'kir',
      'insurance',
      'other',
    ], 'Pilih jenis dokumen');
    if (type == null) return;
    if (!mounted) return;
    final metadata = await _askDocumentMetadata(context, type);
    if (metadata == null) return;
    final file = await _pickFile();
    if (file == null) return;
    await _upload(
      () => ref
          .read(vehicleRepositoryProvider)
          .uploadVehicleDocument(
            vehicleId: widget.vehicleId,
            type: type,
            bytes: file.bytes,
            fileName: file.name,
            documentNumber: metadata.documentNumber,
            expiresAt: metadata.expiresAt,
          ),
      'Dokumen berhasil disimpan.',
    );
  }

  Future<void> _reuploadVehicleDocument(VerificationDocument document) async {
    final file = await _pickFile();
    if (file == null) return;
    await _upload(
      () => ref
          .read(vehicleRepositoryProvider)
          .reuploadVehicleDocument(
            vehicleId: widget.vehicleId,
            documentId: document.id,
            bytes: file.bytes,
            fileName: file.name,
          ),
      'Dokumen berhasil diunggah ulang.',
    );
  }

  Future<void> _upload(Future<void> Function() action, String success) async {
    try {
      await action();
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(success)));
      await _load();
    } catch (error) {
      if (mounted) _showError(context, error);
    }
  }
}

class _DocumentMetadata {
  const _DocumentMetadata({this.documentNumber, this.expiresAt});
  final String? documentNumber;
  final String? expiresAt;
}

Future<_DocumentMetadata?> _askDocumentMetadata(
  BuildContext context,
  String type,
) => showDialog<_DocumentMetadata>(
  context: context,
  builder: (_) => _DocumentMetadataDialog(type: type),
);

class _DocumentMetadataDialog extends StatefulWidget {
  const _DocumentMetadataDialog({required this.type});
  final String type;

  @override
  State<_DocumentMetadataDialog> createState() =>
      _DocumentMetadataDialogState();
}

class _DocumentMetadataDialogState extends State<_DocumentMetadataDialog> {
  final _formKey = GlobalKey<FormState>();
  final _number = TextEditingController();
  DateTime? _expiresAt;

  @override
  void dispose() {
    _number.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text('Data ${_typeLabel(widget.type)}'),
    content: Form(
      key: _formKey,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextFormField(
            controller: _number,
            decoration: const InputDecoration(
              labelText: 'Nomor dokumen',
              hintText: 'Contoh: STNK-123456',
            ),
            validator:
                (value) =>
                    value == null || value.trim().isEmpty
                        ? 'Nomor dokumen wajib diisi.'
                        : null,
          ),
          const SizedBox(height: 16),
          OutlinedButton.icon(
            onPressed: _pickExpiry,
            icon: const Icon(Icons.calendar_month_outlined),
            label: Text(
              _expiresAt == null
                  ? 'Pilih tanggal berlaku (opsional)'
                  : 'Berlaku sampai ${_apiDate(_expiresAt!)}',
            ),
          ),
        ],
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Batal'),
      ),
      FilledButton(onPressed: _submit, child: const Text('Lanjut pilih file')),
    ],
  );

  Future<void> _pickExpiry() async {
    final now = DateTime.now();
    final selected = await showDatePicker(
      context: context,
      initialDate: _expiresAt ?? now.add(const Duration(days: 365)),
      firstDate: DateTime(now.year, now.month, now.day),
      lastDate: now.add(const Duration(days: 365 * 20)),
    );
    if (selected != null && mounted) {
      setState(() => _expiresAt = selected);
    }
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.pop(
      context,
      _DocumentMetadata(
        documentNumber: _number.text.trim(),
        expiresAt: _expiresAt == null ? null : _apiDate(_expiresAt!),
      ),
    );
  }
}

String _apiDate(DateTime value) =>
    '${value.year.toString().padLeft(4, '0')}-'
    '${value.month.toString().padLeft(2, '0')}-'
    '${value.day.toString().padLeft(2, '0')}';

class _VehicleCard extends StatelessWidget {
  const _VehicleCard({required this.vehicle, required this.onTap});
  final DriverVehicle vehicle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Card(
    color: Colors.white,
    child: ListTile(
      onTap: onTap,
      leading: const CircleAvatar(child: Icon(Icons.directions_car_outlined)),
      title: Text(vehicle.name),
      subtitle: Text(
        '${vehicle.plateNumber} • ${vehicle.capacity} penumpang\n'
        '${vehicle.documents.length} dokumen • ${vehicle.photos.length} foto',
      ),
      trailing: _VerificationChip(vehicle.verificationStatus),
    ),
  );
}

class _VehicleHeader extends StatelessWidget {
  const _VehicleHeader(this.vehicle);
  final DriverVehicle vehicle;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(20),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(22),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                vehicle.name,
                style: const TextStyle(
                  fontSize: 23,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            _VerificationChip(vehicle.verificationStatus),
          ],
        ),
        const SizedBox(height: 10),
        Text('${vehicle.plateNumber} • ${vehicle.capacity} penumpang'),
        if (vehicle.brand != null || vehicle.model != null)
          Text(
            [
              vehicle.brand,
              vehicle.model,
              vehicle.year?.toString(),
            ].whereType<String>().join(' '),
          ),
        if (vehicle.rejectionReason?.isNotEmpty == true) ...[
          const SizedBox(height: 14),
          Text(
            vehicle.rejectionReason!,
            style: TextStyle(color: Theme.of(context).colorScheme.error),
          ),
        ],
      ],
    ),
  );
}

class _DocumentTile extends StatelessWidget {
  const _DocumentTile({required this.document, this.onReupload});
  final VerificationDocument document;
  final VoidCallback? onReupload;

  @override
  Widget build(BuildContext context) => Card(
    color: Colors.white,
    child: ListTile(
      leading: const Icon(Icons.description_outlined),
      title: Text(_typeLabel(document.type)),
      subtitle: Text(
        [
          if (document.documentNumber?.isNotEmpty == true)
            document.documentNumber!,
          if (document.rejectionReason?.isNotEmpty == true)
            document.rejectionReason!,
        ].join('\n'),
      ),
      trailing:
          onReupload == null
              ? _VerificationChip(document.verificationStatus)
              : TextButton(
                onPressed: onReupload,
                child: const Text('Unggah ulang'),
              ),
    ),
  );
}

class _VerificationChip extends StatelessWidget {
  const _VerificationChip(this.status);
  final String status;

  @override
  Widget build(BuildContext context) => Chip(
    label: Text(switch (status) {
      'approved' => 'Disetujui',
      'rejected' => 'Ditolak',
      _ => 'Menunggu',
    }),
    visualDensity: VisualDensity.compact,
  );
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);
  final String text;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Text(
      text,
      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
    ),
  );
}

class _EmptyCard extends StatelessWidget {
  const _EmptyCard(this.text);
  final String text;
  @override
  Widget build(BuildContext context) => Card(
    color: Colors.white,
    child: Padding(
      padding: const EdgeInsets.all(20),
      child: Text(text, style: const TextStyle(color: DriverDesign.muted)),
    ),
  );
}

class _ErrorState extends StatelessWidget {
  const _ErrorState({required this.error, required this.onRetry});
  final Object error;
  final Future<void> Function() onRetry;
  @override
  Widget build(BuildContext context) => Center(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(_errorMessage(error)),
        const SizedBox(height: 12),
        FilledButton(onPressed: onRetry, child: const Text('Coba lagi')),
      ],
    ),
  );
}

class _PickedFile {
  const _PickedFile(this.name, this.bytes);
  final String name;
  final Uint8List bytes;
}

Future<_PickedFile?> _pickFile({
  List<String> extensions = const ['jpg', 'jpeg', 'png', 'pdf'],
}) async {
  final result = await FilePicker.platform.pickFiles(
    type: FileType.custom,
    allowedExtensions: extensions,
    withData: true,
  );
  final file = result?.files.singleOrNull;
  final bytes = file?.bytes;
  return file == null || bytes == null ? null : _PickedFile(file.name, bytes);
}

Future<String?> _chooseType(
  BuildContext context,
  List<String> types,
  String title,
) => showModalBottomSheet<String>(
  context: context,
  builder:
      (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(title: Text(title)),
            ...types.map(
              (type) => ListTile(
                title: Text(_typeLabel(type)),
                onTap: () => Navigator.pop(context, type),
              ),
            ),
          ],
        ),
      ),
);

void _showError(BuildContext context, Object error) => ScaffoldMessenger.of(
  context,
).showSnackBar(SnackBar(content: Text(_errorMessage(error))));

String _errorMessage(Object error) {
  if (error is ApiException) {
    for (final messages in error.fieldErrors.values) {
      if (messages.isNotEmpty) return messages.first;
    }
    return error.message;
  }
  return error.toString();
}

String _typeLabel(String type) => switch (type.toLowerCase()) {
  'ktp' => 'KTP',
  'sim' => 'SIM',
  'stnk' => 'STNK',
  'kir' => 'KIR',
  'insurance' => 'Asuransi',
  'front' => 'Depan',
  'back' => 'Belakang',
  'left' => 'Kiri',
  'right' => 'Kanan',
  'interior' => 'Interior',
  'photo' || 'profile_photo' => 'Pas foto',
  _ => 'Lainnya',
};

String? _nullable(String value) => value.trim().isEmpty ? null : value.trim();
