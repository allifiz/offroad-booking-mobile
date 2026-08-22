import 'package:api_client/api_client.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../driver_design.dart';
import '../driver_ui.dart';
import 'driver_travel_group.dart';
import 'travel_group_repository.dart';

class DriverTravelGroupPage extends ConsumerStatefulWidget {
  const DriverTravelGroupPage({this.embedded = false, super.key});
  final bool embedded;
  @override
  ConsumerState<DriverTravelGroupPage> createState() =>
      _DriverTravelGroupPageState();
}

class _DriverTravelGroupPageState extends ConsumerState<DriverTravelGroupPage> {
  late Future<List<DriverTravelGroup>> _future;
  @override
  void initState() {
    super.initState();
    _reload();
  }

  void _reload() {
    _future = ref.read(travelGroupRepositoryProvider).list();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      automaticallyImplyLeading: !widget.embedded,
      title: const Text('Travel Group'),
    ),
    floatingActionButton: FloatingActionButton.extended(
      onPressed: () async {
        final created = await Navigator.of(context).push<bool>(
          MaterialPageRoute(builder: (_) => const TravelGroupCreatePage()),
        );
        if (created == true) setState(_reload);
      },
      backgroundColor: DriverPalette.navy,
      foregroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      icon: const Icon(Icons.add_rounded),
      label: const Text('Ajukan trip'),
    ),
    body: FutureBuilder<List<DriverTravelGroup>>(
      future: _future,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const DriverLoadingView(label: 'Menyiapkan Travel Group...');
        }
        if (snapshot.hasError) {
          return _Message(
            message:
                snapshot.error is ApiException
                    ? (snapshot.error! as ApiException).message
                    : 'Gagal memuat Travel Group.',
            onRetry: () => setState(_reload),
          );
        }
        final groups = snapshot.data ?? const [];
        if (groups.isEmpty) return const _Empty();
        return RefreshIndicator(
          onRefresh: () async {
            setState(_reload);
            await _future;
          },
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 100),
            children: [
              const DriverPageIntro(
                eyebrow: 'Kolaborasi armada',
                title: 'Rencanakan perjalanan bersama',
                subtitle:
                    'Ajukan kebutuhan trip, pantau keputusan admin, dan lihat kesiapan seluruh armada.',
              ),
              const SizedBox(height: 18),
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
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
                child: Row(
                  children: [
                    const DriverIconBadge(
                      Icons.groups_2_rounded,
                      color: DriverPalette.mint,
                      backgroundColor: Color(0x1FFFFFFF),
                      size: 48,
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${groups.length} pengajuan',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 22,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                          const Text(
                            'Pantau review dan kesiapan trip kamu.',
                            style: TextStyle(color: Colors.white70),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              ...groups.map(
                (group) => _GroupCard(
                  group: group,
                  onChanged: () => setState(_reload),
                  onOpen: () async {
                    await Navigator.of(context).push<void>(
                      MaterialPageRoute(
                        builder: (_) => TravelGroupDetailPage(id: group.id),
                      ),
                    );
                    setState(_reload);
                  },
                ),
              ),
            ],
          ),
        );
      },
    ),
  );
}

class _GroupCard extends ConsumerWidget {
  const _GroupCard({
    required this.group,
    required this.onChanged,
    required this.onOpen,
  });
  final DriverTravelGroup group;
  final VoidCallback onChanged;
  final VoidCallback onOpen;
  @override
  Widget build(BuildContext context, WidgetRef ref) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: DriverSurface(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  group.name,
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              _Status(status: group.status),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              const Icon(
                Icons.landscape_outlined,
                size: 18,
                color: DriverDesign.muted,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  group.packageName ?? 'Paket wisata',
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              const Icon(
                Icons.calendar_month_outlined,
                size: 18,
                color: DriverDesign.muted,
              ),
              const SizedBox(width: 8),
              Text(_formatDate(group.tourDate)),
              const SizedBox(width: 18),
              const Icon(
                Icons.directions_car_outlined,
                size: 18,
                color: DriverDesign.muted,
              ),
              const SizedBox(width: 8),
              Text('${group.requiredVehicleCount} armada'),
            ],
          ),
          if (group.rejectionReason != null)
            Padding(
              padding: const EdgeInsets.only(top: 10),
              child: Text(
                'Alasan: ${group.rejectionReason}',
                style: const TextStyle(color: Colors.red),
              ),
            ),
          if (group.canCancel)
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: () async {
                  final confirmed = await showDialog<bool>(
                    context: context,
                    builder:
                        (context) => AlertDialog(
                          title: const Text('Batalkan pengajuan?'),
                          content: const Text(
                            'Pengajuan yang dibatalkan tidak dapat diproses oleh admin.',
                          ),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(context, false),
                              child: const Text('Kembali'),
                            ),
                            FilledButton(
                              onPressed: () => Navigator.pop(context, true),
                              child: const Text('Batalkan'),
                            ),
                          ],
                        ),
                  );
                  if (confirmed == true) {
                    await ref
                        .read(travelGroupRepositoryProvider)
                        .cancel(group.id);
                    onChanged();
                  }
                },
                child: const Text('Batalkan pengajuan'),
              ),
            ),
          const Divider(height: 18),
          InkWell(
            onTap: onOpen,
            child: const Padding(
              padding: EdgeInsets.symmetric(vertical: 4),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Text(
                    'Lihat progres operasional',
                    style: TextStyle(
                      color: DriverDesign.primary,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  SizedBox(width: 6),
                  Icon(Icons.arrow_forward, color: DriverDesign.primary),
                ],
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

class TravelGroupDetailPage extends ConsumerStatefulWidget {
  const TravelGroupDetailPage({required this.id, super.key});
  final int id;

  @override
  ConsumerState<TravelGroupDetailPage> createState() =>
      _TravelGroupDetailPageState();
}

class _TravelGroupDetailPageState extends ConsumerState<TravelGroupDetailPage> {
  late Future<DriverTravelGroup> _future;

  @override
  void initState() {
    super.initState();
    _reload();
  }

  void _reload() {
    _future = ref.read(travelGroupRepositoryProvider).show(widget.id);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Detail Travel Group')),
    body: FutureBuilder<DriverTravelGroup>(
      future: _future,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const DriverLoadingView(label: 'Membuka progres armada...');
        }
        if (snapshot.hasError) {
          return _Message(
            message:
                snapshot.error is ApiException
                    ? (snapshot.error! as ApiException).message
                    : 'Gagal memuat detail Travel Group.',
            onRetry: () => setState(_reload),
          );
        }
        final group = snapshot.data!;
        return RefreshIndicator(
          onRefresh: () async {
            setState(_reload);
            await _future;
          },
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
            children: [
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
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
                        Expanded(
                          child: Text(
                            group.name,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 23,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ),
                        _Status(status: group.status, dark: true),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Text(
                      '${group.packageName ?? 'Paket wisata'} • ${_formatDate(group.tourDate)}',
                      style: const TextStyle(color: Colors.white70),
                    ),
                    const SizedBox(height: 20),
                    Row(
                      children: [
                        Expanded(
                          child: _Metric(
                            label: 'Kesiapan armada',
                            value:
                                '${group.filledVehicleCount}/${group.requiredVehicleCount}',
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _Metric(
                            label: 'Booking',
                            value: group.bookingCode ?? 'Belum ada',
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              _FleetNotice(group: group),
              const SizedBox(height: 18),
              const DriverSectionHeader(
                title: 'Driver dan kendaraan',
                subtitle: 'Satu baris mewakili satu pasangan armada',
              ),
              const SizedBox(height: 10),
              _FleetTile(
                name: group.leaderName ?? 'Kamu',
                detail:
                    '${group.leaderVehicleName ?? 'Kendaraan belum ditetapkan'} • ${group.leaderPlateNumber ?? '-'}',
                status: 'leader',
              ),
              ...group.additionalAssignments.map(
                (item) => _FleetTile(
                  name: item.driverName,
                  detail: '${item.vehicleName} • ${item.plateNumber}',
                  status: item.status,
                ),
              ),
              const SizedBox(height: 18),
              DriverSurface(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Reward organizer',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: 12),
                    _RewardRow(
                      label: 'Diajukan',
                      value: _rupiah(group.leaderRewardRequestedRupiah),
                    ),
                    _RewardRow(
                      label: 'Disetujui admin',
                      value:
                          group.leaderRewardApprovedRupiah == null
                              ? 'Menunggu keputusan'
                              : _rupiah(group.leaderRewardApprovedRupiah!),
                    ),
                    if (group.leaderRewardTotalPoints != null)
                      _RewardRow(
                        label:
                            group.rewardStatus == 'quoted'
                                ? 'Total poin dikunci'
                                : 'Estimasi total poin',
                        value: '${group.leaderRewardTotalPoints} poin',
                      ),
                  ],
                ),
              ),
              if (group.additionalAssignments.isEmpty &&
                  group.requiredVehicleCount > 1)
                const Padding(
                  padding: EdgeInsets.only(top: 8),
                  child: Text(
                    'Admin belum mengirim penawaran untuk armada tambahan.',
                    style: TextStyle(color: DriverDesign.muted),
                  ),
                ),
              if (group.notes?.isNotEmpty == true) ...[
                const SizedBox(height: 22),
                const Text(
                  'Catatan operasional',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900),
                ),
                const SizedBox(height: 8),
                DriverSurface(child: Text(group.notes!)),
              ],
              if (group.rejectionReason?.isNotEmpty == true) ...[
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: DriverPalette.dangerSoft,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      color: DriverPalette.danger.withValues(alpha: .16),
                    ),
                  ),
                  child: Text(
                    'Alasan penolakan: ${group.rejectionReason}',
                    style: const TextStyle(color: DriverPalette.danger),
                  ),
                ),
              ],
            ],
          ),
        );
      },
    ),
  );
}

class _Metric extends StatelessWidget {
  const _Metric({required this.label, required this.value});
  final String label;
  final String value;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: Colors.white.withValues(alpha: .1),
      borderRadius: BorderRadius.circular(14),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(color: Colors.white60, fontSize: 11),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w900,
          ),
        ),
      ],
    ),
  );
}

class _FleetNotice extends StatelessWidget {
  const _FleetNotice({required this.group});
  final DriverTravelGroup group;
  @override
  Widget build(BuildContext context) {
    final ready = group.fleetReady;
    final text = switch (group.status) {
      'pending' => 'Pengajuan menunggu keputusan admin.',
      'rejected' => 'Pengajuan ditolak dan tidak dilanjutkan.',
      _ when !group.hasBooking =>
        'Proposal disetujui. Admin belum menghubungkan booking customer.',
      _ when ready => 'Kebutuhan armada sudah terpenuhi.',
      _ =>
        '${group.requiredVehicleCount - group.filledVehicleCount} armada tambahan masih dibutuhkan.',
    };
    final color = ready ? DriverDesign.success : DriverDesign.orange;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withValues(alpha: .1),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Icon(
            ready ? Icons.check_circle_outline : Icons.info_outline,
            color: color,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }
}

class _FleetTile extends StatelessWidget {
  const _FleetTile({
    required this.name,
    required this.detail,
    required this.status,
  });
  final String name;
  final String detail;
  final String status;
  @override
  Widget build(BuildContext context) {
    final label = switch (status) {
      'leader' => 'Leader aktif',
      'accepted' => 'Diterima',
      'offered' => 'Ditawarkan',
      'rejected' => 'Ditolak',
      'cancelled' => 'Dibatalkan',
      _ => status,
    };
    final statusColor =
        status == 'rejected' || status == 'cancelled'
            ? DriverPalette.danger
            : DriverPalette.primary;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: DriverSurface(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            const DriverIconBadge(Icons.directions_car_outlined),
            const SizedBox(width: 13),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(name, style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 3),
                  Text(detail, style: Theme.of(context).textTheme.bodySmall),
                ],
              ),
            ),
            DriverStatusBadge(label: label, color: statusColor),
          ],
        ),
      ),
    );
  }
}

class TravelGroupCreatePage extends ConsumerStatefulWidget {
  const TravelGroupCreatePage({super.key});
  @override
  ConsumerState<TravelGroupCreatePage> createState() =>
      _TravelGroupCreatePageState();
}

class _TravelGroupCreatePageState extends ConsumerState<TravelGroupCreatePage> {
  final _key = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _vehicles = TextEditingController(text: '1');
  final _leaderReward = TextEditingController(text: '0');
  final _limit = TextEditingController();
  final _notes = TextEditingController();
  late Future<List<ProposalPackage>> _packages;
  late Future<List<ProposalVehicle>> _leaderVehicles;
  ProposalPackage? _package;
  ProposalVehicle? _leaderVehicle;
  DateTime? _date;
  bool _saving = false;
  @override
  void initState() {
    super.initState();
    _packages = ref.read(travelGroupRepositoryProvider).packages();
    _leaderVehicles = ref.read(travelGroupRepositoryProvider).vehicles();
  }

  @override
  void dispose() {
    _name.dispose();
    _vehicles.dispose();
    _leaderReward.dispose();
    _limit.dispose();
    _notes.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Ajukan Travel Group')),
    body: Form(
      key: _key,
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const DriverPageIntro(
            eyebrow: 'Proposal baru',
            title: 'Rencana perjalanan',
            subtitle:
                'Kamu otomatis menjadi leader awal. Admin akan meninjau dan membantu memenuhi kebutuhan armada.',
          ),
          const SizedBox(height: 18),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFFEAF2FF),
              borderRadius: BorderRadius.circular(18),
            ),
            child: const Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.info_outline, color: DriverDesign.primary),
                SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Kamu tidak perlu menerima assignment lagi. Sebagai leader, kamu otomatis mengisi armada pertama.',
                    style: TextStyle(color: DriverDesign.ink, height: 1.4),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          TextFormField(
            controller: _name,
            decoration: const InputDecoration(labelText: 'Nama group'),
            validator:
                (v) =>
                    v == null || v.trim().isEmpty ? 'Nama wajib diisi.' : null,
          ),
          const SizedBox(height: 14),
          FutureBuilder<List<ProposalPackage>>(
            future: _packages,
            builder:
                (_, s) => DropdownButtonFormField<ProposalPackage>(
                  value: _package,
                  decoration: const InputDecoration(
                    labelText: 'Paket / tujuan',
                  ),
                  items:
                      (s.data ?? const [])
                          .map(
                            (p) =>
                                DropdownMenuItem(value: p, child: Text(p.name)),
                          )
                          .toList(),
                  onChanged: (v) => setState(() => _package = v),
                  validator: (v) => v == null ? 'Pilih paket.' : null,
                ),
          ),
          const SizedBox(height: 14),
          FutureBuilder<List<ProposalVehicle>>(
            future: _leaderVehicles,
            builder:
                (_, snapshot) => DropdownButtonFormField<ProposalVehicle>(
                  value: _leaderVehicle,
                  decoration: const InputDecoration(
                    labelText: 'Kendaraan yang kamu bawa',
                    helperText:
                        'Hanya kendaraan approved dan available yang ditampilkan.',
                  ),
                  items:
                      (snapshot.data ?? const [])
                          .map(
                            (vehicle) => DropdownMenuItem(
                              value: vehicle,
                              child: Text(
                                '${vehicle.name} • ${vehicle.plateNumber}',
                              ),
                            ),
                          )
                          .toList(),
                  onChanged: (value) => setState(() => _leaderVehicle = value),
                  validator:
                      (value) =>
                          value == null ? 'Pilih kendaraan leader.' : null,
                ),
          ),
          const SizedBox(height: 14),
          OutlinedButton.icon(
            onPressed: _pickDate,
            icon: const Icon(Icons.calendar_month),
            label: Text(
              _date == null ? 'Pilih tanggal perjalanan' : _formatDate(_date),
            ),
          ),
          const SizedBox(height: 14),
          TextFormField(
            controller: _leaderReward,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              labelText: 'Reward organizer yang diajukan (rupiah)',
              helperText:
                  'Kelipatan Rp1.000. Admin akan meninjau dan dapat menyesuaikannya.',
            ),
            validator: (v) {
              final amount = int.tryParse(v ?? '');
              if (amount == null || amount < 0 || amount % 1000 != 0) {
                return 'Gunakan nominal kelipatan Rp1.000.';
              }
              return null;
            },
          ),
          const SizedBox(height: 14),
          TextFormField(
            controller: _vehicles,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              labelText: 'Perkiraan kebutuhan kendaraan',
              helperText:
                  'Jumlah final mengikuti peserta saat customer memilih referral ini.',
            ),
            validator: (v) {
              final n = int.tryParse(v ?? '');
              return n == null || n < 1 || n > 50
                  ? 'Isi 1–50 kendaraan.'
                  : null;
            },
          ),
          const SizedBox(height: 14),
          TextFormField(
            controller: _limit,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              labelText: 'Perkiraan/batas peserta (opsional)',
            ),
          ),
          const SizedBox(height: 14),
          TextFormField(
            controller: _notes,
            maxLines: 4,
            decoration: const InputDecoration(
              labelText: 'Catatan operasional (opsional)',
            ),
          ),
          const SizedBox(height: 24),
          FilledButton(
            onPressed: _saving ? null : _submit,
            child:
                _saving
                    ? const SizedBox.square(
                      dimension: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                    : const Text('Kirim untuk ditinjau admin'),
          ),
        ],
      ),
    ),
  );
  Future<void> _pickDate() async {
    final now = DateTime.now();
    final value = await showDatePicker(
      context: context,
      firstDate: now,
      lastDate: DateTime(now.year + 2),
      initialDate: _date ?? now,
    );
    if (value != null) setState(() => _date = value);
  }

  Future<void> _submit() async {
    if (!_key.currentState!.validate() || _date == null) {
      if (_date == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Tanggal perjalanan wajib dipilih.')),
        );
      }
      return;
    }
    setState(() => _saving = true);
    try {
      await ref
          .read(travelGroupRepositoryProvider)
          .create(
            name: _name.text.trim(),
            packageId: _package!.id,
            date: _date!,
            vehicleCount: int.parse(_vehicles.text),
            leaderVehicleId: _leaderVehicle!.id,
            leaderRewardRupiah: int.parse(_leaderReward.text),
            memberLimit: int.tryParse(_limit.text),
            notes: _notes.text.trim(),
          );
      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              e is ApiException ? e.message : 'Gagal mengirim pengajuan.',
            ),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }
}

class _Status extends StatelessWidget {
  const _Status({required this.status, this.dark = false});
  final String status;
  final bool dark;
  @override
  Widget build(BuildContext context) {
    final (label, color) = switch (status) {
      'open' => ('Disetujui', DriverDesign.success),
      'pending' => ('Menunggu review', const Color(0xFFE58A00)),
      'rejected' => ('Ditolak', const Color(0xFFC63D3D)),
      'cancelled' => ('Dibatalkan', DriverDesign.muted),
      'closed' => ('Selesai', DriverDesign.primary),
      _ => (status, DriverDesign.muted),
    };
    final displayColor =
        !dark
            ? color
            : switch (status) {
              'open' || 'closed' => DriverPalette.mint,
              'pending' => const Color(0xFFFFC27A),
              'rejected' => const Color(0xFFFFA9A9),
              _ => Colors.white70,
            };
    return DriverStatusBadge(label: label, color: displayColor);
  }
}

class _Empty extends StatelessWidget {
  const _Empty();
  @override
  Widget build(BuildContext context) => const DriverMessageState(
    icon: Icons.groups_2_outlined,
    title: 'Belum ada Travel Group',
    message:
        'Tekan “Ajukan trip” untuk membuat rencana perjalanan bersama yang baru.',
  );
}

class _Message extends StatelessWidget {
  const _Message({required this.message, required this.onRetry});
  final String message;
  final VoidCallback onRetry;
  @override
  Widget build(BuildContext context) => DriverMessageState(
    icon: Icons.cloud_off_rounded,
    title: 'Travel Group belum dapat dimuat',
    message: message,
    actionLabel: 'Coba lagi',
    onAction: onRetry,
  );
}

class _RewardRow extends StatelessWidget {
  const _RewardRow({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Row(
      children: [
        Expanded(
          child: Text(label, style: const TextStyle(color: DriverDesign.muted)),
        ),
        Text(value, style: const TextStyle(fontWeight: FontWeight.w900)),
      ],
    ),
  );
}

String _rupiah(int value) {
  final digits = value.toString();
  final parts = <String>[];
  for (var end = digits.length; end > 0; end -= 3) {
    parts.insert(0, digits.substring((end - 3).clamp(0, end), end));
  }
  return 'Rp${parts.join('.')}';
}

String _formatDate(DateTime? value) =>
    value == null
        ? '-'
        : '${value.day.toString().padLeft(2, '0')}/${value.month.toString().padLeft(2, '0')}/${value.year}';
