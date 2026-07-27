import 'dart:async';

import 'package:api_client/api_client.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'assignments/assignment_pages.dart';
import 'main.dart' show DriverDashboard, driverSessionProvider;
import 'wallet/wallet_pages.dart';
import 'vehicles/vehicle_pages.dart';

class DriverDesign {
  static const ink = Color(0xFF1B1E28);
  static const primary = Color(0xFF0D6EFD);
  static const hero = Color(0xFF5874FF);
  static const orange = Color(0xFFFF7A18);
  static const mint = Color(0xFF37FABF);
  static const muted = Color(0xFF7D848D);
  static const surface = Color(0xFFF7F7F9);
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
    setState(() => _index = value);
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
    final pages = [
      _HomeView(
        dashboard: widget.dashboard,
        available: _available,
        updatingAvailability: _updatingAvailability,
        onAvailabilityChanged: _updateAvailability,
        onOpenTrips: () => _changeTab(1),
        onRefresh: _refreshDashboard,
      ),
      const AssignmentListPage(),
      const _MessagesView(),
      _ProfileView(dashboard: widget.dashboard),
    ];
    return Scaffold(
      body: IndexedStack(index: _index, children: pages),
      floatingActionButton:
          _index == 2
              ? FloatingActionButton(
                backgroundColor: DriverDesign.primary,
                foregroundColor: Colors.white,
                onPressed: () => _showUnavailable(context),
                child: const Icon(Icons.search),
              )
              : null,
      bottomNavigationBar: _BottomNav(index: _index, onChanged: _changeTab),
    );
  }
}

class _HomeView extends StatelessWidget {
  const _HomeView({
    required this.dashboard,
    required this.available,
    required this.updatingAvailability,
    required this.onAvailabilityChanged,
    required this.onOpenTrips,
    required this.onRefresh,
  });
  final DriverDashboard dashboard;
  final bool available;
  final bool updatingAvailability;
  final ValueChanged<bool> onAvailabilityChanged;
  final VoidCallback onOpenTrips;
  final Future<void> Function() onRefresh;

  @override
  Widget build(BuildContext context) => RefreshIndicator(
    onRefresh: onRefresh,
    child: ListView(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 32),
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
              Text(
                dashboard.user.name,
                style: const TextStyle(color: DriverDesign.ink),
              ),
              const Spacer(),
              IconButton(
                onPressed: () {},
                icon: const Icon(Icons.notifications_none_rounded),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        const Text(
          'Wisata offroad garut',
          style: TextStyle(
            fontSize: 30,
            fontWeight: FontWeight.w800,
            color: DriverDesign.ink,
          ),
        ),
        const SizedBox(height: 20),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          decoration: BoxDecoration(
            color: DriverDesign.orange,
            borderRadius: BorderRadius.circular(12),
            boxShadow: const [
              BoxShadow(
                color: Colors.black26,
                blurRadius: 5,
                offset: Offset(0, 3),
              ),
            ],
          ),
          child: Row(
            children: [
              const Expanded(
                child: Text(
                  'Siap Menerima Trip?',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              Switch(
                value: available,
                onChanged: updatingAvailability ? null : onAvailabilityChanged,
                activeColor: DriverDesign.mint,
                activeTrackColor: DriverDesign.mint.withValues(alpha: .45),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        Container(
          decoration: BoxDecoration(
            color: DriverDesign.hero,
            borderRadius: BorderRadius.circular(28),
          ),
          padding: const EdgeInsets.fromLTRB(12, 22, 12, 28),
          child: Column(
            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 38),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black26,
                      blurRadius: 4,
                      offset: Offset(0, 4),
                    ),
                  ],
                ),
                child: Center(
                  child: Text(
                    'Ada Trip ${dashboard.assignmentCount} menunggu',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: _ActionButton(
                      label: 'Kelola Trip',
                      color: DriverDesign.mint,
                      onPressed: onOpenTrips,
                    ),
                  ),
                  const SizedBox(width: 22),
                  Expanded(
                    child: _ActionButton(
                      label: 'Riwayat Trip',
                      color: Colors.white,
                      onPressed: onOpenTrips,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 28),
              _TripPreview(
                count: dashboard.assignmentCount,
                onTap: onOpenTrips,
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

class _TripPreview extends StatelessWidget {
  const _TripPreview({required this.count, required this.onTap});
  final int count;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(16),
    child: Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              color: DriverDesign.surface,
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Icon(
              Icons.landscape_outlined,
              color: DriverDesign.primary,
              size: 34,
            ),
          ),
          const SizedBox(width: 14),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Assignment terbaru',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
                SizedBox(height: 8),
                Text(
                  'Buka untuk melihat detail trip',
                  style: TextStyle(color: DriverDesign.muted),
                ),
              ],
            ),
          ),
          const Icon(Icons.chevron_right, color: DriverDesign.muted),
        ],
      ),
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
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
    ),
    child: Text(label, style: const TextStyle(fontWeight: FontWeight.bold)),
  );
}

class _MessagesView extends StatelessWidget {
  const _MessagesView();
  @override
  Widget build(BuildContext context) => const _SimplePage(
    title: 'Pesan',
    subtitle: 'Belum ada pesan baru',
    icon: Icons.chat_bubble_outline,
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
        'Profil',
        style: TextStyle(
          fontSize: 24,
          fontWeight: FontWeight.bold,
          color: DriverDesign.ink,
        ),
      ),
      const SizedBox(height: 24),
      CircleAvatar(
        radius: 42,
        backgroundColor: DriverDesign.surface,
        child: Text(
          dashboard.user.name[0].toUpperCase(),
          style: const TextStyle(fontSize: 30, color: DriverDesign.primary),
        ),
      ),
      const SizedBox(height: 12),
      Center(
        child: Text(
          dashboard.user.name,
          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
      ),
      Center(
        child: Text(
          dashboard.user.email,
          style: const TextStyle(color: DriverDesign.muted),
        ),
      ),
      const SizedBox(height: 28),
      _ProfileTile(
        label: 'Status verifikasi',
        value: dashboard.verificationStatus,
      ),
      _ProfileTile(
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
        label: 'Poin & penarikan',
        value: '${dashboard.availablePoints} poin tersedia',
        onTap:
            () => Navigator.of(context).push<void>(
              MaterialPageRoute(builder: (_) => const DriverWalletPage()),
            ),
      ),
      _ProfileTile(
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
  const _ProfileTile({required this.label, required this.value, this.onTap});
  final String label;
  final String value;
  final VoidCallback? onTap;
  @override
  Widget build(BuildContext context) => Card(
    color: Colors.white,
    child: ListTile(
      onTap: onTap,
      title: Text(label),
      subtitle: Text(value),
      trailing: const Icon(Icons.chevron_right),
    ),
  );
}

class _SimplePage extends StatelessWidget {
  const _SimplePage({
    required this.title,
    required this.subtitle,
    required this.icon,
  });
  final String title, subtitle;
  final IconData icon;
  @override
  Widget build(BuildContext context) => Center(
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(icon, size: 56, color: DriverDesign.primary),
        const SizedBox(height: 16),
        Text(
          title,
          style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        Text(subtitle, style: const TextStyle(color: DriverDesign.muted)),
      ],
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
        icon: Icon(Icons.chat_bubble_outline),
        label: 'Pesan',
      ),
      NavigationDestination(
        icon: Icon(Icons.person_outline),
        selectedIcon: Icon(Icons.person),
        label: 'Profil',
      ),
    ],
  );
}

void _showUnavailable(BuildContext context) =>
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Pesan akan tersedia saat backend messaging aktif.'),
      ),
    );
