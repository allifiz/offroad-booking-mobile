import 'dart:async';

import 'package:api_client/api_client.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'assignments/assignment_pages.dart';
import 'assignments/assignment_repository.dart';
import 'main.dart' show DriverDashboard, driverSessionProvider;
import 'wallet/wallet_pages.dart';
import 'vehicles/vehicle_pages.dart';
import 'travel_groups/travel_group_pages.dart';

class DriverDesign {
  static const ink = Color(0xFF1B1E28);
  static const primary = Color(0xFF0D6EFD);
  static const hero = Color(0xFF5874FF);
  static const orange = Color(0xFFFF7A18);
  static const mint = Color(0xFF37FABF);
  static const muted = Color(0xFF7D848D);
  static const surface = Color(0xFFF7F7F9);
  static const canvas = Color(0xFFF4F6FA);
  static const border = Color(0xFFE5E9F0);
  static const success = Color(0xFF138A60);
  static const navy = Color(0xFF17243A);
}

String _verificationLabel(String status) => switch (status) {
  'approved' => 'Driver terverifikasi',
  'rejected' => 'Verifikasi ditolak',
  'suspended' => 'Akun ditangguhkan',
  'pending' => 'Menunggu verifikasi',
  _ => 'Status belum tersedia',
};

Color _verificationColor(String status) => switch (status) {
  'approved' => DriverDesign.success,
  'rejected' || 'suspended' => const Color(0xFFC63D3D),
  _ => DriverDesign.orange,
};

String _availabilityRestriction(DriverDashboard dashboard) {
  if (dashboard.availabilityStatus == 'suspended') {
    return 'Hubungi admin untuk mengaktifkan kembali akun.';
  }
  if (dashboard.verificationStatus == 'rejected') {
    return 'Perbaiki data yang ditolak sebelum menerima trip.';
  }
  return 'Availability aktif setelah verifikasi admin disetujui.';
}

class DriverShell extends ConsumerStatefulWidget {
  const DriverShell({required this.dashboard, super.key});
  final DriverDashboard dashboard;

  @override
  ConsumerState<DriverShell> createState() => _DriverShellState();
}

class _DriverShellState extends ConsumerState<DriverShell>
    with WidgetsBindingObserver {
  static const _refreshInterval = Duration(seconds: 10);

  int _index = 0;
  AssignmentScope _assignmentScope = AssignmentScope.active;
  int _assignmentRefreshVersion = 0;
  int _groupRefreshVersion = 0;
  late bool _available;
  bool _updatingAvailability = false;
  bool _refreshing = false;
  Timer? _refreshTimer;

  @override
  void initState() {
    super.initState();
    _available = widget.dashboard.availabilityStatus == 'available';
    WidgetsBinding.instance.addObserver(this);
    _refreshTimer = Timer.periodic(
      _refreshInterval,
      (_) => _refreshDashboard(),
    );
  }

  @override
  void didUpdateWidget(covariant DriverShell oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!_updatingAvailability &&
        oldWidget.dashboard.availabilityStatus !=
            widget.dashboard.availabilityStatus) {
      _available = widget.dashboard.availabilityStatus == 'available';
    }
  }

  @override
  void dispose() {
    _refreshTimer?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _refreshDashboard();
    }
  }

  Future<void> _refreshDashboard() async {
    if (_refreshing || !mounted) return;
    _refreshing = true;
    try {
      await ref.read(driverSessionProvider.notifier).refreshSilently();
    } finally {
      _refreshing = false;
    }
  }

  void _changeTab(int value) {
    setState(() {
      _index = value;
      if (value == 1) _assignmentRefreshVersion++;
      if (value == 2) _groupRefreshVersion++;
    });
    _refreshDashboard();
  }

  void _openAssignments(AssignmentScope scope) {
    setState(() {
      _assignmentScope = scope;
      _assignmentRefreshVersion++;
      _index = 1;
    });
    _refreshDashboard();
  }

  Future<void> _updateAvailability(bool value) async {
    if (_updatingAvailability) return;
    final previous = _available;
    setState(() {
      _available = value;
      _updatingAvailability = true;
    });
    try {
      await ref.read(driverSessionProvider.notifier).updateAvailability(value);
    } catch (error) {
      if (!mounted) return;
      setState(() => _available = previous);
      final message =
          error is ApiException ? error.message : 'Gagal mengubah status.';
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(message)));
    } finally {
      if (mounted) setState(() => _updatingAvailability = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final availabilityEnabled =
        widget.dashboard.verificationStatus == 'approved' &&
        widget.dashboard.availabilityStatus != 'suspended';
    final pages = [
      _HomeView(
        dashboard: widget.dashboard,
        available: _available && availabilityEnabled,
        updatingAvailability: _updatingAvailability,
        availabilityEnabled: availabilityEnabled,
        onAvailabilityChanged: _updateAvailability,
        onOpenActiveTrips: () => _openAssignments(AssignmentScope.active),
        onOpenTripHistory: () => _openAssignments(AssignmentScope.history),
        onOpenGroups: () => _changeTab(2),
        onRefresh: _refreshDashboard,
      ),
      AssignmentListPage(
        key: ValueKey('assignments-$_assignmentRefreshVersion'),
        initialScope: _assignmentScope,
      ),
      DriverTravelGroupPage(
        key: ValueKey('groups-$_groupRefreshVersion'),
        embedded: true,
      ),
      _ProfileView(dashboard: widget.dashboard),
    ];
    return Scaffold(
      body: IndexedStack(index: _index, children: pages),
      bottomNavigationBar: _BottomNav(index: _index, onChanged: _changeTab),
    );
  }
}

class _HomeView extends StatelessWidget {
  const _HomeView({
    required this.dashboard,
    required this.available,
    required this.updatingAvailability,
    required this.availabilityEnabled,
    required this.onAvailabilityChanged,
    required this.onOpenActiveTrips,
    required this.onOpenTripHistory,
    required this.onOpenGroups,
    required this.onRefresh,
  });
  final DriverDashboard dashboard;
  final bool available;
  final bool updatingAvailability;
  final bool availabilityEnabled;
  final ValueChanged<bool> onAvailabilityChanged;
  final VoidCallback onOpenActiveTrips;
  final VoidCallback onOpenTripHistory;
  final VoidCallback onOpenGroups;
  final Future<void> Function() onRefresh;

  @override
  Widget build(BuildContext context) => RefreshIndicator(
    onRefresh: onRefresh,
    child: ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
      children: [
        SafeArea(
          bottom: false,
          child: Row(
            children: [
              CircleAvatar(
                radius: 22,
                backgroundColor: DriverDesign.surface,
                child: Text(
                  dashboard.user.name.isEmpty
                      ? '?'
                      : dashboard.user.name[0].toUpperCase(),
                  style: const TextStyle(
                    color: DriverDesign.primary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Selamat datang',
                      style: TextStyle(color: DriverDesign.muted, fontSize: 12),
                    ),
                    Text(
                      dashboard.user.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: DriverDesign.ink,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 7,
                ),
                decoration: BoxDecoration(
                  color: _verificationColor(
                    dashboard.verificationStatus,
                  ).withValues(alpha: .1),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  _verificationLabel(dashboard.verificationStatus),
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    color: _verificationColor(dashboard.verificationStatus),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        const Text(
          'Pusat operasional',
          style: TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.w900,
            color: DriverDesign.ink,
            letterSpacing: -.5,
          ),
        ),
        const SizedBox(height: 6),
        const Text(
          'Kelola kesiapan, perjalanan, dan pengajuan group dari satu tempat.',
          style: TextStyle(color: DriverDesign.muted, height: 1.45),
        ),
        const SizedBox(height: 18),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          decoration: BoxDecoration(
            color:
                available ? const Color(0xFFE8F7F0) : const Color(0xFFFFF4DC),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color:
                  available ? const Color(0xFFBCE8D5) : const Color(0xFFFFDC96),
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: available ? DriverDesign.success : DriverDesign.orange,
                  borderRadius: BorderRadius.circular(13),
                ),
                child: Icon(
                  available ? Icons.check_rounded : Icons.pause_rounded,
                  color: Colors.white,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      dashboard.availabilityStatus == 'suspended'
                          ? 'Akun driver ditangguhkan'
                          : available
                          ? 'Siap menerima trip'
                          : 'Sedang tidak tersedia',
                      style: const TextStyle(
                        color: DriverDesign.ink,
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      !availabilityEnabled
                          ? _availabilityRestriction(dashboard)
                          : available
                          ? 'Admin dapat menugaskan perjalanan baru.'
                          : 'Aktifkan saat kamu siap menerima tugas.',
                      style: const TextStyle(
                        color: DriverDesign.muted,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              Switch(
                value: available,
                onChanged:
                    updatingAvailability || !availabilityEnabled
                        ? null
                        : onAvailabilityChanged,
                activeColor: Colors.white,
                activeTrackColor: DriverDesign.success,
              ),
            ],
          ),
        ),
        if (dashboard.verificationStatus == 'rejected' &&
            dashboard.rejectionReason?.isNotEmpty == true) ...[
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: const Color(0xFFFFECEC),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Text(
              'Verifikasi ditolak: ${dashboard.rejectionReason}',
              style: const TextStyle(
                color: Color(0xFFC63D3D),
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
        const SizedBox(height: 18),
        Container(
          decoration: BoxDecoration(
            color: DriverDesign.navy,
            borderRadius: BorderRadius.circular(24),
          ),
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              Row(
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: .1),
                      borderRadius: BorderRadius.circular(15),
                    ),
                    child: const Icon(Icons.route_rounded, color: Colors.white),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Assignment perjalanan',
                          style: TextStyle(color: Colors.white70, fontSize: 12),
                        ),
                        Text(
                          '${dashboard.assignmentCount} tugas aktif',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 22,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: _ActionButton(
                      label: 'Kelola Trip',
                      color: DriverDesign.mint,
                      onPressed: onOpenActiveTrips,
                    ),
                  ),
                  const SizedBox(width: 22),
                  Expanded(
                    child: _ActionButton(
                      label: 'Riwayat Trip',
                      color: Colors.white,
                      onPressed: onOpenTripHistory,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 22),
        const Text(
          'Akses cepat',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w900,
            color: DriverDesign.ink,
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _QuickAccess(
                icon: Icons.groups_2_outlined,
                label: 'Travel Group',
                caption: 'Ajukan trip',
                onTap: onOpenGroups,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _QuickAccess(
                icon: Icons.account_balance_wallet_outlined,
                label: 'Poin',
                caption: '${dashboard.availablePoints} tersedia',
                onTap:
                    () => Navigator.of(context).push<void>(
                      MaterialPageRoute(
                        builder: (_) => const DriverWalletPage(),
                      ),
                    ),
              ),
            ),
          ],
        ),
      ],
    ),
  );
}

class _ActionButton extends StatelessWidget {
  const _ActionButton({
    required this.label,
    required this.color,
    required this.onPressed,
  });
  final String label;
  final Color color;
  final VoidCallback onPressed;
  @override
  Widget build(BuildContext context) => ElevatedButton(
    onPressed: onPressed,
    style: ElevatedButton.styleFrom(
      backgroundColor: color,
      foregroundColor: DriverDesign.ink,
      elevation: 2,
      padding: const EdgeInsets.symmetric(vertical: 16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
    ),
    child: Text(label, style: const TextStyle(fontWeight: FontWeight.bold)),
  );
}

class _QuickAccess extends StatelessWidget {
  const _QuickAccess({
    required this.icon,
    required this.label,
    required this.caption,
    required this.onTap,
  });
  final IconData icon;
  final String label;
  final String caption;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
    color: Colors.white,
    borderRadius: BorderRadius.circular(20),
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          border: Border.all(color: DriverDesign.border),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: DriverDesign.primary.withValues(alpha: .09),
                borderRadius: BorderRadius.circular(13),
              ),
              child: Icon(icon, color: DriverDesign.primary),
            ),
            const SizedBox(height: 14),
            Text(
              label,
              style: const TextStyle(
                fontWeight: FontWeight.w900,
                color: DriverDesign.ink,
              ),
            ),
            const SizedBox(height: 3),
            Text(
              caption,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(color: DriverDesign.muted, fontSize: 12),
            ),
          ],
        ),
      ),
    ),
  );
}

class _ProfileView extends ConsumerWidget {
  const _ProfileView({required this.dashboard});
  final DriverDashboard dashboard;
  @override
  Widget build(BuildContext context, WidgetRef ref) => ListView(
    padding: const EdgeInsets.fromLTRB(20, 50, 20, 24),
    children: [
      const Text(
        'Akun saya',
        style: TextStyle(
          fontSize: 26,
          fontWeight: FontWeight.w900,
          color: DriverDesign.ink,
        ),
      ),
      const SizedBox(height: 24),
      Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: DriverDesign.navy,
          borderRadius: BorderRadius.circular(24),
        ),
        child: Row(
          children: [
            CircleAvatar(
              radius: 34,
              backgroundColor: Colors.white.withValues(alpha: .12),
              child: Text(
                dashboard.user.name[0].toUpperCase(),
                style: const TextStyle(
                  fontSize: 25,
                  fontWeight: FontWeight.w900,
                  color: Colors.white,
                ),
              ),
            ),
            const SizedBox(width: 15),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    dashboard.user.name,
                    style: const TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.w900,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    dashboard.user.email,
                    style: const TextStyle(color: Colors.white70),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    dashboard.availabilityStatus == 'suspended'
                        ? 'Akun ditangguhkan'
                        : _verificationLabel(dashboard.verificationStatus),
                    style: const TextStyle(
                      color: DriverDesign.mint,
                      fontWeight: FontWeight.w800,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      const SizedBox(height: 28),
      const Text(
        'Operasional',
        style: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w900,
          color: DriverDesign.ink,
        ),
      ),
      const SizedBox(height: 10),
      _ProfileTile(
        icon: Icons.person_outline,
        label: 'Data pribadi',
        value: 'Nama, telepon, alamat, dan tanggal lahir',
        onTap:
            () => Navigator.of(context).push<void>(
              MaterialPageRoute(
                builder: (_) => DriverProfileEditPage(dashboard: dashboard),
              ),
            ),
      ),
      _ProfileTile(
        icon: Icons.groups_2_outlined,
        label: 'Travel Group',
        value: 'Ajukan trip dan pantau review admin',
        onTap:
            () => Navigator.of(context).push<void>(
              MaterialPageRoute(builder: (_) => const DriverTravelGroupPage()),
            ),
      ),
      _ProfileTile(
        icon: Icons.account_balance_wallet_outlined,
        label: 'Poin & penarikan',
        value: '${dashboard.availablePoints} poin tersedia',
        onTap:
            () => Navigator.of(context).push<void>(
              MaterialPageRoute(builder: (_) => const DriverWalletPage()),
            ),
      ),
      _ProfileTile(
        icon: Icons.directions_car_outlined,
        label: 'Kendaraan & dokumen',
        value: 'Kelola data dan status verifikasi',
        onTap:
            () => Navigator.of(context).push<void>(
              MaterialPageRoute(builder: (_) => const VehicleListPage()),
            ),
      ),
      const SizedBox(height: 20),
      OutlinedButton.icon(
        onPressed: () => _confirmLogout(context, ref),
        icon: const Icon(Icons.logout),
        label: const Text('Keluar'),
        style: OutlinedButton.styleFrom(
          foregroundColor: Theme.of(context).colorScheme.error,
          side: BorderSide(color: Theme.of(context).colorScheme.error),
          minimumSize: const Size.fromHeight(48),
        ),
      ),
    ],
  );

  Future<void> _confirmLogout(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder:
          (context) => AlertDialog(
            title: const Text('Keluar dari akun?'),
            content: const Text(
              'Anda perlu masuk kembali untuk melihat assignment dan perjalanan.',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text('Batal'),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(context, true),
                child: const Text('Keluar'),
              ),
            ],
          ),
    );
    if (confirmed == true) {
      await ref.read(driverSessionProvider.notifier).logout();
    }
  }
}

class DriverProfileEditPage extends ConsumerStatefulWidget {
  const DriverProfileEditPage({required this.dashboard, super.key});

  final DriverDashboard dashboard;

  @override
  ConsumerState<DriverProfileEditPage> createState() =>
      _DriverProfileEditPageState();
}

class _DriverProfileEditPageState extends ConsumerState<DriverProfileEditPage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _phone;
  late final TextEditingController _address;
  DateTime? _dateOfBirth;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _name = TextEditingController(text: widget.dashboard.user.name);
    _phone = TextEditingController(text: widget.dashboard.user.phone);
    _address = TextEditingController(text: widget.dashboard.address);
    _dateOfBirth = DateTime.tryParse(widget.dashboard.dateOfBirth ?? '');
  }

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _address.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Edit profil')),
    body: Form(
      key: _formKey,
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          TextFormField(
            controller: _name,
            decoration: const InputDecoration(labelText: 'Nama lengkap'),
            validator:
                (value) =>
                    value == null || value.trim().isEmpty
                        ? 'Nama wajib diisi.'
                        : null,
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _phone,
            keyboardType: TextInputType.phone,
            decoration: const InputDecoration(labelText: 'Nomor telepon'),
            validator:
                (value) =>
                    value == null || value.trim().isEmpty
                        ? 'Nomor telepon wajib diisi.'
                        : null,
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _address,
            minLines: 2,
            maxLines: 4,
            decoration: const InputDecoration(labelText: 'Alamat'),
          ),
          const SizedBox(height: 12),
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Tanggal lahir'),
            subtitle: Text(
              _dateOfBirth == null
                  ? 'Belum diisi'
                  : _dateOfBirth!.toIso8601String().split('T').first,
            ),
            trailing: const Icon(Icons.calendar_month_outlined),
            onTap: _pickDate,
          ),
          const SizedBox(height: 24),
          FilledButton(
            onPressed: _saving ? null : _save,
            child:
                _saving
                    ? const SizedBox.square(
                      dimension: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                    : const Text('Simpan profil'),
          ),
        ],
      ),
    ),
  );

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final selected = await showDatePicker(
      context: context,
      initialDate: _dateOfBirth ?? DateTime(now.year - 25),
      firstDate: DateTime(1900),
      lastDate: DateTime(now.year, now.month, now.day - 1),
    );
    if (selected != null && mounted) setState(() => _dateOfBirth = selected);
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    try {
      await ref
          .read(driverSessionProvider.notifier)
          .updateProfile(
            name: _name.text.trim(),
            phone: _phone.text.trim(),
            address: _address.text.trim().isEmpty ? null : _address.text.trim(),
            dateOfBirth: _dateOfBirth?.toIso8601String().split('T').first,
          );
      if (mounted) Navigator.of(context).pop();
    } catch (error) {
      if (!mounted) return;
      final message =
          error is ApiException ? error.message : 'Gagal memperbarui profil.';
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(message)));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }
}

class _ProfileTile extends StatelessWidget {
  const _ProfileTile({
    required this.icon,
    required this.label,
    required this.value,
    this.onTap,
  });
  final IconData icon;
  final String label;
  final String value;
  final VoidCallback? onTap;
  @override
  Widget build(BuildContext context) => Card(
    color: Colors.white,
    margin: const EdgeInsets.only(bottom: 10),
    child: ListTile(
      onTap: onTap,
      leading: Container(
        width: 42,
        height: 42,
        decoration: BoxDecoration(
          color: DriverDesign.primary.withValues(alpha: .08),
          borderRadius: BorderRadius.circular(13),
        ),
        child: Icon(icon, color: DriverDesign.primary, size: 21),
      ),
      title: Text(label),
      subtitle: Text(value),
      trailing: const Icon(Icons.chevron_right),
    ),
  );
}

class _BottomNav extends StatelessWidget {
  const _BottomNav({required this.index, required this.onChanged});
  final int index;
  final ValueChanged<int> onChanged;
  @override
  Widget build(BuildContext context) => NavigationBar(
    selectedIndex: index,
    onDestinationSelected: onChanged,
    backgroundColor: Colors.white,
    indicatorColor: DriverDesign.primary.withValues(alpha: .12),
    destinations: const [
      NavigationDestination(
        icon: Icon(Icons.home_outlined),
        selectedIcon: Icon(Icons.home),
        label: 'Home',
      ),
      NavigationDestination(
        icon: Icon(Icons.calendar_month_outlined),
        selectedIcon: Icon(Icons.calendar_month),
        label: 'Trip',
      ),
      NavigationDestination(
        icon: Icon(Icons.groups_2_outlined),
        selectedIcon: Icon(Icons.groups_2),
        label: 'Group',
      ),
      NavigationDestination(
        icon: Icon(Icons.person_outline),
        selectedIcon: Icon(Icons.person),
        label: 'Profil',
      ),
    ],
  );
}
