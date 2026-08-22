import 'package:api_client/api_client.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../driver_design.dart';
import '../driver_ui.dart';
import 'driver_wallet.dart';
import 'wallet_repository.dart';

final walletRepositoryProvider = Provider<WalletRepository>(
  (_) => throw UnimplementedError('WalletRepository must be overridden'),
);

class DriverWalletPage extends ConsumerStatefulWidget {
  const DriverWalletPage({super.key});

  @override
  ConsumerState<DriverWalletPage> createState() => _DriverWalletPageState();
}

class _DriverWalletPageState extends ConsumerState<DriverWalletPage> {
  bool _loading = true;
  Object? _error;
  PointSummary? _summary;
  List<PointLedgerEntry> _ledger = const [];
  List<DriverWithdrawal> _withdrawals = const [];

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
      final repository = ref.read(walletRepositoryProvider);
      final results = await Future.wait([
        repository.summary(),
        repository.ledger(),
        repository.withdrawals(),
      ]);
      if (!mounted) return;
      setState(() {
        _summary = results[0] as PointSummary;
        _ledger = (results[1] as WalletPageData<PointLedgerEntry>).items;
        _withdrawals = (results[2] as WalletPageData<DriverWithdrawal>).items;
      });
    } catch (error) {
      if (mounted) setState(() => _error = error);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Poin & Penarikan')),
    body:
        _loading && _summary == null
            ? const DriverLoadingView(label: 'Menghitung saldo poin...')
            : _error != null && _summary == null
            ? _WalletError(error: _error!, onRetry: _refresh)
            : RefreshIndicator(
              onRefresh: _refresh,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
                children: [
                  const DriverPageIntro(
                    eyebrow: 'Hasil kerja',
                    title: 'Poin & penarikan',
                    subtitle:
                        'Pantau poin tersedia, saldo tertahan, dan seluruh proses pencairan.',
                  ),
                  const SizedBox(height: 18),
                  _BalanceCard(summary: _summary!),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: DriverPalette.orangeSoft,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(
                        color: DriverPalette.orange.withValues(alpha: .2),
                      ),
                    ),
                    child: const Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          Icons.info_outline,
                          color: DriverDesign.orange,
                          size: 20,
                        ),
                        SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'Nilai dan kebijakan biaya mengikuti konfigurasi backend. Periksa ringkasan sebelum mengajukan penarikan.',
                            style: TextStyle(
                              fontSize: 12,
                              color: DriverDesign.ink,
                              height: 1.4,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  FilledButton.icon(
                    onPressed:
                        _summary!.availablePoints <= 0 ? null : _openWithdrawal,
                    icon: const Icon(Icons.account_balance_wallet_outlined),
                    label: const Text('Tarik poin'),
                    style: FilledButton.styleFrom(
                      backgroundColor: DriverDesign.primary,
                      minimumSize: const Size.fromHeight(50),
                    ),
                  ),
                  const SizedBox(height: 28),
                  const _SectionTitle('Riwayat poin'),
                  if (_ledger.isEmpty)
                    const _EmptyCard('Belum ada transaksi poin.')
                  else
                    ..._ledger.map(_LedgerTile.new),
                  const SizedBox(height: 24),
                  const _SectionTitle('Riwayat penarikan'),
                  if (_withdrawals.isEmpty)
                    const _EmptyCard('Belum ada pengajuan penarikan.')
                  else
                    ..._withdrawals.map(_WithdrawalTile.new),
                ],
              ),
            ),
  );

  Future<void> _openWithdrawal() async {
    final created = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => WithdrawalRequestPage(summary: _summary!),
      ),
    );
    if (created == true) await _refresh();
  }
}

class WithdrawalRequestPage extends ConsumerStatefulWidget {
  const WithdrawalRequestPage({required this.summary, super.key});

  final PointSummary summary;

  @override
  ConsumerState<WithdrawalRequestPage> createState() =>
      _WithdrawalRequestPageState();
}

class _WithdrawalRequestPageState extends ConsumerState<WithdrawalRequestPage> {
  final _formKey = GlobalKey<FormState>();
  final _points = TextEditingController();
  final _bank = TextEditingController();
  final _accountNumber = TextEditingController();
  final _accountName = TextEditingController();
  bool _submitting = false;

  @override
  void dispose() {
    _points.dispose();
    _bank.dispose();
    _accountNumber.dispose();
    _accountName.dispose();
    super.dispose();
  }

  int get _requestedPoints =>
      int.tryParse(_points.text.replaceAll(RegExp(r'\D'), '')) ?? 0;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Tarik Poin')),
    body: Form(
      key: _formKey,
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const DriverPageIntro(
            eyebrow: 'Pencairan',
            title: 'Tarik poin',
            subtitle:
                'Masukkan rekening tujuan dan jumlah poin yang ingin diajukan.',
          ),
          const SizedBox(height: 18),
          _BalanceCard(summary: widget.summary, compact: true),
          const SizedBox(height: 14),
          const DriverSectionHeader(
            title: 'Rekening tujuan',
            subtitle: 'Pastikan nama pemilik sama dengan data rekening bank.',
          ),
          const SizedBox(height: 24),
          TextFormField(
            controller: _bank,
            textCapitalization: TextCapitalization.words,
            decoration: const InputDecoration(
              labelText: 'Nama bank',
              prefixIcon: Icon(Icons.account_balance_outlined),
              border: OutlineInputBorder(),
            ),
            validator: _required,
          ),
          const SizedBox(height: 14),
          TextFormField(
            controller: _accountNumber,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              labelText: 'Nomor rekening',
              prefixIcon: Icon(Icons.numbers),
              border: OutlineInputBorder(),
            ),
            validator: _required,
          ),
          const SizedBox(height: 14),
          TextFormField(
            controller: _accountName,
            textCapitalization: TextCapitalization.words,
            decoration: const InputDecoration(
              labelText: 'Nama pemilik rekening',
              prefixIcon: Icon(Icons.person_outline),
              border: OutlineInputBorder(),
            ),
            validator: _required,
          ),
          const SizedBox(height: 14),
          TextFormField(
            controller: _points,
            keyboardType: TextInputType.number,
            onChanged: (_) => setState(() {}),
            decoration: const InputDecoration(
              labelText: 'Jumlah poin',
              prefixIcon: Icon(Icons.toll_outlined),
              border: OutlineInputBorder(),
            ),
            validator: (value) {
              final points = int.tryParse(
                value?.replaceAll(RegExp(r'\D'), '') ?? '',
              );
              if (points == null || points <= 0) {
                return 'Masukkan jumlah poin yang valid.';
              }
              if (points > widget.summary.availablePoints) {
                return 'Poin tersedia tidak mencukupi.';
              }
              return null;
            },
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: DriverPalette.sky,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: DriverPalette.primary.withValues(alpha: .12),
              ),
            ),
            child: Row(
              children: [
                const Text(
                  'Perkiraan diterima',
                  style: TextStyle(color: DriverDesign.muted),
                ),
                const Spacer(),
                Text(
                  _rupiah(_requestedPoints * widget.summary.rupiahPerPoint),
                  style: const TextStyle(
                    color: DriverDesign.primary,
                    fontSize: 18,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          FilledButton(
            onPressed: _submitting ? null : _confirm,
            style: FilledButton.styleFrom(
              backgroundColor: DriverDesign.primary,
              minimumSize: const Size.fromHeight(50),
            ),
            child:
                _submitting
                    ? const SizedBox.square(
                      dimension: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                    : const Text('Lanjutkan'),
          ),
        ],
      ),
    ),
  );

  String? _required(String? value) =>
      value == null || value.trim().isEmpty ? 'Bagian ini wajib diisi.' : null;

  Future<void> _confirm() async {
    if (!_formKey.currentState!.validate()) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder:
          (context) => AlertDialog(
            title: const Text('Ajukan penarikan?'),
            content: Text(
              '${_points.text} poin akan ditahan untuk pengajuan '
              '${_rupiah(_requestedPoints * widget.summary.rupiahPerPoint)} '
              'ke ${_bank.text.trim()} • ${_accountNumber.text.trim()}.',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text('Periksa kembali'),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(context, true),
                child: const Text('Ajukan'),
              ),
            ],
          ),
    );
    if (confirmed != true || !mounted) return;
    setState(() => _submitting = true);
    try {
      await ref
          .read(walletRepositoryProvider)
          .requestWithdrawal(
            points: _requestedPoints,
            bankName: _bank.text.trim(),
            accountNumber: _accountNumber.text.trim(),
            accountName: _accountName.text.trim(),
          );
      if (!mounted) return;
      await showDialog<void>(
        context: context,
        builder:
            (context) => AlertDialog(
              icon: const Icon(
                Icons.check_circle,
                color: DriverDesign.mint,
                size: 52,
              ),
              title: const Text('Pengajuan berhasil dibuat'),
              content: const Text(
                'Poin sedang ditahan dan pengajuan menunggu proses admin.',
              ),
              actions: [
                FilledButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Lihat riwayat'),
                ),
              ],
            ),
      );
      if (mounted) Navigator.pop(context, true);
    } catch (error) {
      if (!mounted) return;
      final message =
          error is ApiException
              ? error.fieldErrors.values.expand((item) => item).firstOrNull ??
                  error.message
              : 'Pengajuan tidak dapat dibuat.';
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(message)));
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }
}

class _BalanceCard extends StatelessWidget {
  const _BalanceCard({required this.summary, this.compact = false});
  final PointSummary summary;
  final bool compact;

  @override
  Widget build(BuildContext context) => Container(
    padding: EdgeInsets.all(compact ? 18 : 24),
    decoration: BoxDecoration(
      gradient: const LinearGradient(
        colors: [DriverPalette.navyLight, DriverPalette.navy],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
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
              Icons.toll_outlined,
              color: DriverPalette.mint,
              backgroundColor: Color(0x1FFFFFFF),
            ),
            const SizedBox(width: 12),
            const Text(
              'Saldo poin tersedia',
              style: TextStyle(color: Colors.white70),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Text(
          '${summary.availablePoints} poin',
          style: TextStyle(
            color: Colors.white,
            fontSize: compact ? 25 : 30,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          _rupiah(summary.availableAmount),
          style: const TextStyle(color: Colors.white),
        ),
        if (!compact) ...[
          const SizedBox(height: 18),
          Text(
            '${summary.heldPoints} poin sedang ditahan '
            '(${_rupiah(summary.heldAmount)})',
            style: const TextStyle(color: Colors.white70),
          ),
        ],
      ],
    ),
  );
}

class _LedgerTile extends StatelessWidget {
  const _LedgerTile(this.entry);
  final PointLedgerEntry entry;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: DriverSurface(
      padding: const EdgeInsets.all(14),
      child: Row(
        children: [
          DriverIconBadge(
            entry.addsAvailablePoints
                ? Icons.add_rounded
                : Icons.remove_rounded,
            color:
                entry.addsAvailablePoints
                    ? DriverPalette.success
                    : DriverPalette.orange,
            backgroundColor:
                entry.addsAvailablePoints
                    ? DriverPalette.successSoft
                    : DriverPalette.orangeSoft,
          ),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  entry.description.isEmpty
                      ? _ledgerLabel(entry.type)
                      : entry.description,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 3),
                Text(
                  '${entry.availableBalanceAfter} poin tersedia',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
          Text(
            '${entry.addsAvailablePoints ? '+' : '-'}${entry.points}',
            style: const TextStyle(fontWeight: FontWeight.w900),
          ),
        ],
      ),
    ),
  );
}

class _WithdrawalTile extends StatelessWidget {
  const _WithdrawalTile(this.withdrawal);
  final DriverWithdrawal withdrawal;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: DriverSurface(
      padding: const EdgeInsets.all(14),
      child: Row(
        children: [
          const DriverIconBadge(Icons.account_balance_outlined),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _rupiah(withdrawal.amount),
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 3),
                Text(
                  '${withdrawal.bankName} • ${withdrawal.maskedAccountNumber}\n${withdrawal.points} poin',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
          _StatusChip(withdrawal.status),
        ],
      ),
    ),
  );
}

class _StatusChip extends StatelessWidget {
  const _StatusChip(this.status);
  final String status;

  @override
  Widget build(BuildContext context) => Chip(
    label: Text(_withdrawalStatus(status)),
    visualDensity: VisualDensity.compact,
  );
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: DriverSectionHeader(title: text),
  );
}

class _EmptyCard extends StatelessWidget {
  const _EmptyCard(this.message);
  final String message;

  @override
  Widget build(BuildContext context) => DriverSurface(
    child: Row(
      children: [
        const DriverIconBadge(Icons.receipt_long_outlined),
        const SizedBox(width: 14),
        Expanded(
          child: Text(message, style: Theme.of(context).textTheme.bodyMedium),
        ),
      ],
    ),
  );
}

class _WalletError extends StatelessWidget {
  const _WalletError({required this.error, required this.onRetry});
  final Object error;
  final Future<void> Function() onRetry;

  @override
  Widget build(BuildContext context) => DriverMessageState(
    icon: Icons.account_balance_wallet_outlined,
    title: 'Saldo belum dapat dimuat',
    message:
        error is ApiException
            ? (error as ApiException).message
            : 'Data poin tidak dapat dimuat.',
    actionLabel: 'Coba lagi',
    onAction: onRetry,
  );
}

String _rupiah(int value) {
  final digits = value.abs().toString();
  final grouped = digits.replaceAllMapped(
    RegExp(r'(?=(\d{3})+(?!\d))'),
    (_) => '.',
  );
  return '${value < 0 ? '-' : ''}Rp $grouped';
}

String _ledgerLabel(String type) => switch (type) {
  'credit' => 'Poin masuk',
  'debit' => 'Poin dibayarkan',
  'hold' => 'Poin ditahan',
  'release' => 'Poin dikembalikan',
  _ => 'Transaksi poin',
};

String _withdrawalStatus(String status) => switch (status) {
  'pending' => 'Menunggu',
  'approved' => 'Disetujui',
  'rejected' => 'Ditolak',
  'paid' => 'Dibayar',
  'cancelled' => 'Dibatalkan',
  _ => status,
};
