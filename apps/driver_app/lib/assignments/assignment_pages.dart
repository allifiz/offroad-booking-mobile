import 'package:api_client/api_client.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'assignment_repository.dart';
import 'driver_assignment.dart';
import '../driver_ui.dart';

final assignmentRepositoryProvider = Provider<AssignmentRepository>(
  (_) => throw UnimplementedError('AssignmentRepository must be overridden'),
);

class AssignmentListPage extends ConsumerStatefulWidget {
  const AssignmentListPage({
    this.initialScope = AssignmentScope.active,
    super.key,
  });
  final AssignmentScope initialScope;

  @override
  ConsumerState<AssignmentListPage> createState() => _AssignmentListPageState();
}

class _AssignmentListPageState extends ConsumerState<AssignmentListPage> {
  final _items = <DriverAssignment>[];
  int _page = 0;
  bool _hasMore = true;
  bool _loading = true;
  bool _loadingMore = false;
  Object? _error;
  late AssignmentScope _scope;

  @override
  void initState() {
    super.initState();
    _scope = widget.initialScope;
    Future.microtask(_refresh);
  }

  Future<void> _refresh() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final result = await ref
          .read(assignmentRepositoryProvider)
          .list(scope: _scope);
      if (!mounted) return;
      setState(() {
        _items
          ..clear()
          ..addAll(result.items);
        _page = result.currentPage;
        _hasMore = result.hasMore;
      });
    } catch (error) {
      if (mounted) setState(() => _error = error);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _loadMore() async {
    if (_loadingMore || !_hasMore) return;
    setState(() => _loadingMore = true);
    try {
      final result = await ref
          .read(assignmentRepositoryProvider)
          .list(page: _page + 1, scope: _scope);
      if (!mounted) return;
      setState(() {
        _items.addAll(result.items);
        _page = result.currentPage;
        _hasMore = result.hasMore;
      });
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(_errorMessage(error))));
      }
    } finally {
      if (mounted) setState(() => _loadingMore = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Perjalanan')),
    body: Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const DriverPageIntro(
                eyebrow: 'Assignment',
                title: 'Jalur kerja kamu',
                subtitle:
                    'Fokus pada tugas aktif atau buka kembali perjalanan yang sudah selesai.',
              ),
              const SizedBox(height: 18),
              SegmentedButton<AssignmentScope>(
                style: ButtonStyle(
                  minimumSize: const WidgetStatePropertyAll(Size(0, 46)),
                  shape: WidgetStatePropertyAll(
                    RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                  ),
                  side: const WidgetStatePropertyAll(
                    BorderSide(color: DriverPalette.border),
                  ),
                  backgroundColor: WidgetStateProperty.resolveWith(
                    (states) =>
                        states.contains(WidgetState.selected)
                            ? DriverPalette.navy
                            : DriverPalette.surface,
                  ),
                  foregroundColor: WidgetStateProperty.resolveWith(
                    (states) =>
                        states.contains(WidgetState.selected)
                            ? Colors.white
                            : DriverPalette.muted,
                  ),
                ),
                segments: const [
                  ButtonSegment(
                    value: AssignmentScope.active,
                    icon: Icon(Icons.bolt_rounded, size: 17),
                    label: Text('Aktif'),
                  ),
                  ButtonSegment(
                    value: AssignmentScope.history,
                    icon: Icon(Icons.history_rounded, size: 17),
                    label: Text('Riwayat'),
                  ),
                  ButtonSegment(
                    value: AssignmentScope.all,
                    icon: Icon(Icons.grid_view_rounded, size: 17),
                    label: Text('Semua'),
                  ),
                ],
                selected: {_scope},
                onSelectionChanged: (values) {
                  setState(() => _scope = values.single);
                  _refresh();
                },
              ),
            ],
          ),
        ),
        Expanded(child: _body()),
      ],
    ),
  );

  Widget _body() {
    if (_loading) {
      return const DriverLoadingView(label: 'Menyiapkan perjalanan...');
    }
    if (_error != null) {
      return _MessageState(
        icon: Icons.cloud_off_outlined,
        message: _errorMessage(_error!),
        buttonLabel: 'Coba lagi',
        onPressed: _refresh,
      );
    }

    return RefreshIndicator(
      onRefresh: _refresh,
      child:
          _items.isEmpty
              ? _ScrollableEmptyState(scope: _scope)
              : ListView.builder(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
                itemCount: _items.length + (_hasMore ? 1 : 0),
                itemBuilder: (context, index) {
                  if (index == _items.length) {
                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      child: Center(
                        child:
                            _loadingMore
                                ? const CircularProgressIndicator()
                                : OutlinedButton(
                                  onPressed: _loadMore,
                                  child: const Text('Muat lainnya'),
                                ),
                      ),
                    );
                  }
                  final assignment = _items[index];
                  return _AssignmentCard(
                    assignment: assignment,
                    onTap: () async {
                      await Navigator.of(context).push<void>(
                        MaterialPageRoute(
                          builder:
                              (_) => AssignmentDetailPage(id: assignment.id),
                        ),
                      );
                      await _refresh();
                    },
                  );
                },
              ),
    );
  }
}

class AssignmentDetailPage extends ConsumerStatefulWidget {
  const AssignmentDetailPage({required this.id, super.key});

  final int id;

  @override
  ConsumerState<AssignmentDetailPage> createState() =>
      _AssignmentDetailPageState();
}

class _AssignmentDetailPageState extends ConsumerState<AssignmentDetailPage> {
  DriverAssignment? _assignment;
  Object? _error;
  bool _loading = true;
  bool _acting = false;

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
      final result = await ref
          .read(assignmentRepositoryProvider)
          .show(widget.id);
      if (mounted) setState(() => _assignment = result);
    } catch (error) {
      if (mounted) setState(() => _error = error);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _accept() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder:
          (context) => AlertDialog(
            title: const Text('Terima assignment?'),
            content: const Text(
              'Pastikan Anda dan kendaraan tersedia pada tanggal perjalanan.',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text('Batal'),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(context, true),
                child: const Text('Terima'),
              ),
            ],
          ),
    );
    if (confirmed == true) {
      await _runAction(
        () => ref.read(assignmentRepositoryProvider).accept(widget.id),
      );
    }
  }

  Future<void> _reject() async {
    final controller = TextEditingController();
    final reason = await showDialog<String>(
      context: context,
      builder:
          (context) => AlertDialog(
            title: const Text('Tolak assignment'),
            content: TextField(
              controller: controller,
              autofocus: true,
              maxLength: 1000,
              maxLines: 4,
              decoration: const InputDecoration(
                labelText: 'Alasan penolakan',
                hintText: 'Alasan wajib diisi',
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Batal'),
              ),
              FilledButton(
                onPressed: () {
                  final value = controller.text.trim();
                  if (value.isNotEmpty) Navigator.pop(context, value);
                },
                child: const Text('Tolak'),
              ),
            ],
          ),
    );
    controller.dispose();
    if (reason != null && mounted) {
      await _runAction(
        () => ref.read(assignmentRepositoryProvider).reject(widget.id, reason),
      );
    }
  }

  Future<void> _startTrip() => _confirmTripAction(
    title: 'Mulai perjalanan?',
    message:
        'Pastikan customer dan kendaraan sudah siap di titik temu sebelum memulai.',
    confirmLabel: 'Mulai',
    action: () => ref.read(assignmentRepositoryProvider).startTrip(widget.id),
  );

  Future<void> _completeTrip() => _confirmTripAction(
    title: 'Selesaikan perjalanan?',
    message:
        'Tindakan ini menandai perjalanan selesai dan tidak dapat dibatalkan.',
    confirmLabel: 'Selesaikan',
    action:
        () => ref.read(assignmentRepositoryProvider).completeTrip(widget.id),
  );

  Future<void> _confirmTripAction({
    required String title,
    required String message,
    required String confirmLabel,
    required Future<DriverAssignment> Function() action,
  }) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder:
          (context) => AlertDialog(
            title: Text(title),
            content: Text(message),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text('Batal'),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(context, true),
                child: Text(confirmLabel),
              ),
            ],
          ),
    );
    if (confirmed == true) await _runAction(action);
  }

  Future<void> _runAction(Future<DriverAssignment> Function() action) async {
    setState(() => _acting = true);
    try {
      final updated = await action();
      if (!mounted) return;
      setState(() => _assignment = updated);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Assignment berhasil diperbarui.')),
      );
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(_errorMessage(error))));
        await _load();
      }
    } finally {
      if (mounted) setState(() => _acting = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Detail perjalanan')),
    body: _body(),
    bottomNavigationBar: _actions(),
  );

  Widget _body() {
    if (_loading) {
      return const DriverLoadingView(label: 'Membuka detail perjalanan...');
    }
    if (_error != null) {
      return _MessageState(
        icon: Icons.cloud_off_outlined,
        message: _errorMessage(_error!),
        buttonLabel: 'Coba lagi',
        onPressed: _load,
      );
    }
    final item = _assignment!;
    return RefreshIndicator(
      onRefresh: _load,
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [DriverPalette.navyLight, DriverPalette.navy],
              ),
              borderRadius: BorderRadius.circular(28),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x2214233D),
                  blurRadius: 24,
                  offset: Offset(0, 12),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const DriverIconBadge(
                      Icons.route_rounded,
                      color: DriverPalette.mint,
                      backgroundColor: Color(0x1FFFFFFF),
                    ),
                    const Spacer(),
                    _StatusChip(status: item.status, dark: true),
                  ],
                ),
                const SizedBox(height: 20),
                Text(
                  item.packageName,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  '${_date(item.tourDate)} · ${item.participantCount} peserta',
                  style: const TextStyle(color: Colors.white70),
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: .1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    _tripStatusLabel(item.tripStatus),
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          _DetailSection(
            title: 'Informasi perjalanan',
            icon: Icons.map_outlined,
            children: [
              _DetailRow(label: 'Kode booking', value: item.bookingCode),
              _DetailRow(label: 'Titik temu', value: item.meetingPoint ?? '-'),
              if (item.bookingNotes?.isNotEmpty == true)
                _DetailRow(label: 'Catatan booking', value: item.bookingNotes!),
            ],
          ),
          const SizedBox(height: 14),
          if (item.reward != null) ...[
            _DetailSection(
              title: 'Reward perjalanan',
              icon: Icons.stars_rounded,
              children: [
                _DetailRow(
                  label:
                      item.reward!.isLocked ? 'Poin dikunci' : 'Estimasi poin',
                  value: '${item.reward!.totalPoints} poin',
                ),
                _DetailRow(
                  label: 'Diberikan ketika',
                  value: 'Perjalanan selesai',
                ),
              ],
            ),
            const SizedBox(height: 14),
          ],
          if (item.hasTravelGroup &&
              item.tripStatus == DriverTripStatus.ongoing) ...[
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFFEAF3FF),
                border: Border.all(color: const Color(0xFFBFDBFE)),
                borderRadius: BorderRadius.circular(18),
              ),
              child: const Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.admin_panel_settings_outlined,
                    color: Color(0xFF2563EB),
                  ),
                  SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Penyelesaian oleh Admin',
                          style: TextStyle(fontWeight: FontWeight.w900),
                        ),
                        SizedBox(height: 4),
                        Text(
                          'Perjalanan Travel Group hanya dapat ditandai selesai oleh Admin setelah seluruh armada selesai bertugas.',
                          style: TextStyle(height: 1.45),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
          ],
          _DetailSection(
            title: 'Customer',
            icon: Icons.person_outline,
            children: [
              _DetailRow(label: 'Nama', value: item.customerName ?? '-'),
              _DetailRow(
                label: 'Nomor telepon',
                value: item.customerPhone ?? '-',
              ),
            ],
          ),
          const SizedBox(height: 14),
          _DetailSection(
            title: 'Kendaraan bertugas',
            icon: Icons.directions_car_outlined,
            children: [
              _DetailRow(label: 'Kendaraan', value: item.vehicleName),
              _DetailRow(label: 'Nomor polisi', value: item.plateNumber),
            ],
          ),
          if (item.rejectionReason?.isNotEmpty == true)
            Padding(
              padding: const EdgeInsets.only(top: 14),
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFECEC),
                  borderRadius: BorderRadius.circular(18),
                ),
                child: _DetailRow(
                  label: 'Alasan penolakan',
                  value: item.rejectionReason!,
                ),
              ),
            ),
          const SizedBox(height: 100),
        ],
      ),
    );
  }

  Widget? _actions() {
    final item = _assignment;
    if (_loading || item == null) return null;
    if (item.canStartTrip || item.canCompleteTrip) {
      final completes = item.canCompleteTrip;
      return SafeArea(
        minimum: const EdgeInsets.all(16),
        child: FilledButton.icon(
          onPressed: _acting ? null : (completes ? _completeTrip : _startTrip),
          icon: Icon(completes ? Icons.flag_outlined : Icons.play_arrow),
          label: Text(
            _acting
                ? 'Memproses...'
                : (completes ? 'Selesaikan perjalanan' : 'Mulai perjalanan'),
          ),
        ),
      );
    }
    if (!item.canRespond) return null;
    return SafeArea(
      minimum: const EdgeInsets.all(16),
      child: Row(
        children: [
          Expanded(
            child: OutlinedButton(
              onPressed: _acting ? null : _reject,
              child: const Text('Tolak'),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: FilledButton(
              onPressed: _acting ? null : _accept,
              child: Text(_acting ? 'Memproses...' : 'Terima'),
            ),
          ),
        ],
      ),
    );
  }
}

class _DetailSection extends StatelessWidget {
  const _DetailSection({
    required this.title,
    required this.icon,
    required this.children,
  });
  final String title;
  final IconData icon;
  final List<Widget> children;
  @override
  Widget build(BuildContext context) => DriverSurface(
    padding: const EdgeInsets.all(18),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            DriverIconBadge(icon, size: 40),
            const SizedBox(width: 12),
            Text(
              title,
              style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16),
            ),
          ],
        ),
        const SizedBox(height: 18),
        ...children,
      ],
    ),
  );
}

class _AssignmentCard extends StatelessWidget {
  const _AssignmentCard({required this.assignment, required this.onTap});
  final DriverAssignment assignment;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: DriverSurface(
      onTap: onTap,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  assignment.packageName,
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
              _StatusChip(status: assignment.status),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              const Icon(
                Icons.calendar_month_outlined,
                size: 18,
                color: Color(0xFF7D848D),
              ),
              const SizedBox(width: 8),
              Text(_date(assignment.tourDate)),
              const SizedBox(width: 18),
              const Icon(
                Icons.directions_car_outlined,
                size: 18,
                color: Color(0xFF7D848D),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  assignment.vehicleName,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Text(
                assignment.bookingCode,
                style: const TextStyle(
                  color: Color(0xFF7D848D),
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const Spacer(),
              const Text(
                'Lihat detail',
                style: TextStyle(
                  color: Color(0xFF0D6EFD),
                  fontWeight: FontWeight.w800,
                  fontSize: 12,
                ),
              ),
              const Icon(
                Icons.chevron_right,
                size: 18,
                color: Color(0xFF0D6EFD),
              ),
            ],
          ),
        ],
      ),
    ),
  );
}

class _StatusChip extends StatelessWidget {
  const _StatusChip({required this.status, this.dark = false});
  final DriverAssignmentStatus status;
  final bool dark;

  @override
  Widget build(BuildContext context) {
    final color = switch (status) {
      DriverAssignmentStatus.accepted => const Color(0xFF138A60),
      DriverAssignmentStatus.offered => const Color(0xFFE58A00),
      DriverAssignmentStatus.rejected ||
      DriverAssignmentStatus.cancelled => const Color(0xFFC63D3D),
      DriverAssignmentStatus.unknown => const Color(0xFF7D848D),
    };
    final displayColor =
        !dark
            ? color
            : switch (status) {
              DriverAssignmentStatus.accepted => DriverPalette.mint,
              DriverAssignmentStatus.offered => const Color(0xFFFFC27A),
              DriverAssignmentStatus.rejected ||
              DriverAssignmentStatus.cancelled => const Color(0xFFFFA9A9),
              DriverAssignmentStatus.unknown => Colors.white70,
            };
    return DriverStatusBadge(label: _statusLabel(status), color: displayColor);
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Text(
            label,
            style: const TextStyle(color: Color(0xFF7D848D), fontSize: 13),
          ),
        ),
        const SizedBox(width: 16),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.right,
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
        ),
      ],
    ),
  );
}

class _ScrollableEmptyState extends StatelessWidget {
  const _ScrollableEmptyState({required this.scope});
  final AssignmentScope scope;

  @override
  Widget build(BuildContext context) => ListView(
    physics: const AlwaysScrollableScrollPhysics(),
    children: [
      const SizedBox(height: 90),
      DriverMessageState(
        icon: Icons.route_outlined,
        title: switch (scope) {
          AssignmentScope.active => 'Tidak ada trip aktif',
          AssignmentScope.history => 'Riwayat masih kosong',
          AssignmentScope.all => 'Belum ada assignment',
        },
        message: switch (scope) {
          AssignmentScope.active => 'Trip baru dari admin akan muncul di sini.',
          AssignmentScope.history =>
            'Perjalanan yang selesai atau dibatalkan akan tersimpan di sini.',
          AssignmentScope.all =>
            'Seluruh assignment kamu akan tampil di halaman ini.',
        },
      ),
    ],
  );
}

class _MessageState extends StatelessWidget {
  const _MessageState({
    required this.icon,
    required this.message,
    required this.buttonLabel,
    required this.onPressed,
  });
  final IconData icon;
  final String message;
  final String buttonLabel;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => DriverMessageState(
    icon: icon,
    title: 'Perjalanan belum dapat dimuat',
    message: message,
    actionLabel: buttonLabel,
    onAction: onPressed,
  );
}

String _errorMessage(Object error) {
  if (error is ApiException) {
    final fieldMessage =
        error.fieldErrors.values.expand((messages) => messages).firstOrNull;
    return fieldMessage ?? error.message;
  }
  return 'Tidak dapat memuat assignment. Periksa koneksi lalu coba lagi.';
}

String _date(DateTime? value) {
  if (value == null) return '-';
  final local = value.toLocal();
  return '${local.day.toString().padLeft(2, '0')}/${local.month.toString().padLeft(2, '0')}/${local.year}';
}

String _statusLabel(DriverAssignmentStatus status) => switch (status) {
  DriverAssignmentStatus.offered => 'Ditawarkan',
  DriverAssignmentStatus.accepted => 'Diterima',
  DriverAssignmentStatus.rejected => 'Ditolak',
  DriverAssignmentStatus.cancelled => 'Dibatalkan',
  DriverAssignmentStatus.unknown => 'Tidak diketahui',
};

String _tripStatusLabel(DriverTripStatus status) => switch (status) {
  DriverTripStatus.pending => 'Menunggu konfirmasi',
  DriverTripStatus.confirmed => 'Siap dimulai',
  DriverTripStatus.ongoing => 'Sedang berjalan',
  DriverTripStatus.completed => 'Selesai',
  DriverTripStatus.cancelled => 'Dibatalkan',
  DriverTripStatus.unknown => 'Tidak diketahui',
};
