import 'package:api_client/api_client.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'assignment_repository.dart';
import 'driver_assignment.dart';

final assignmentRepositoryProvider = Provider<AssignmentRepository>(
  (_) => throw UnimplementedError('AssignmentRepository must be overridden'),
);

class AssignmentListPage extends ConsumerStatefulWidget {
  const AssignmentListPage({super.key});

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
      final result = await ref.read(assignmentRepositoryProvider).list();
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
          .list(page: _page + 1);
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
  Widget build(BuildContext context) =>
      Scaffold(appBar: AppBar(title: const Text('Assignment')), body: _body());

  Widget _body() {
    if (_loading) return const Center(child: CircularProgressIndicator());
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
              ? const _ScrollableEmptyState()
              : ListView.builder(
                padding: const EdgeInsets.all(16),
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
    appBar: AppBar(title: const Text('Detail assignment')),
    body: _body(),
    bottomNavigationBar: _actions(),
  );

  Widget _body() {
    if (_loading) return const Center(child: CircularProgressIndicator());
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
          Row(
            children: [
              Expanded(
                child: Text(
                  item.packageName,
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
              ),
              _StatusChip(status: item.status),
            ],
          ),
          const SizedBox(height: 20),
          _DetailRow(label: 'Kode booking', value: item.bookingCode),
          _DetailRow(
            label: 'Status perjalanan',
            value: _tripStatusLabel(item.tripStatus),
          ),
          _DetailRow(label: 'Tanggal perjalanan', value: _date(item.tourDate)),
          _DetailRow(
            label: 'Jumlah peserta',
            value: '${item.participantCount} orang',
          ),
          _DetailRow(label: 'Titik temu', value: item.meetingPoint ?? '-'),
          const Divider(height: 32),
          _DetailRow(label: 'Customer', value: item.customerName ?? '-'),
          _DetailRow(label: 'Telepon', value: item.customerPhone ?? '-'),
          const Divider(height: 32),
          _DetailRow(label: 'Kendaraan', value: item.vehicleName),
          _DetailRow(label: 'Nomor polisi', value: item.plateNumber),
          if (item.bookingNotes?.isNotEmpty == true)
            _DetailRow(label: 'Catatan booking', value: item.bookingNotes!),
          if (item.rejectionReason?.isNotEmpty == true)
            _DetailRow(label: 'Alasan penolakan', value: item.rejectionReason!),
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

class _AssignmentCard extends StatelessWidget {
  const _AssignmentCard({required this.assignment, required this.onTap});
  final DriverAssignment assignment;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Card(
    margin: const EdgeInsets.only(bottom: 12),
    child: ListTile(
      onTap: onTap,
      title: Text(assignment.packageName),
      subtitle: Text(
        '${_date(assignment.tourDate)} · ${assignment.vehicleName}\n${assignment.bookingCode}',
      ),
      isThreeLine: true,
      trailing: _StatusChip(status: assignment.status),
    ),
  );
}

class _StatusChip extends StatelessWidget {
  const _StatusChip({required this.status});
  final DriverAssignmentStatus status;

  @override
  Widget build(BuildContext context) => Chip(label: Text(_statusLabel(status)));
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 14),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: Theme.of(context).textTheme.labelMedium),
        const SizedBox(height: 3),
        Text(value),
      ],
    ),
  );
}

class _ScrollableEmptyState extends StatelessWidget {
  const _ScrollableEmptyState();

  @override
  Widget build(BuildContext context) => ListView(
    physics: const AlwaysScrollableScrollPhysics(),
    children: const [
      SizedBox(height: 180),
      Icon(Icons.assignment_outlined, size: 48),
      SizedBox(height: 12),
      Text('Belum ada assignment.', textAlign: TextAlign.center),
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
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 48),
          const SizedBox(height: 12),
          Text(message, textAlign: TextAlign.center),
          const SizedBox(height: 16),
          FilledButton(onPressed: onPressed, child: Text(buttonLabel)),
        ],
      ),
    ),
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
