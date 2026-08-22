import 'package:api_client/api_client.dart';
import 'package:auth_core/auth_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_models/shared_models.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import 'assignments/assignment_pages.dart';
import 'assignments/assignment_repository.dart';
import 'driver_design.dart';
import 'notifications/push_notification_service.dart';
import 'registration/driver_registration_page.dart';
import 'registration/driver_registration_repository.dart';
import 'wallet/wallet_pages.dart';
import 'wallet/wallet_repository.dart';
import 'vehicles/vehicle_pages.dart';
import 'vehicles/vehicle_repository.dart';
import 'travel_groups/travel_group_repository.dart';

const _tokenKey = 'sanctum_access_token';

final storageProvider = Provider((_) => const FlutterSecureStorage());

final apiClientProvider = Provider<ApiClient>((ref) {
  final storage = ref.watch(storageProvider);
  final config = ApiConfig.fromDartDefines();
  return ApiClient(
    baseUrl: config.baseUrl,
    tokenReader: () => storage.read(key: _tokenKey),
    onUnauthorized: () async {
      await storage.delete(key: _tokenKey);
      ref.invalidate(driverSessionProvider);
    },
  );
});

final authRepositoryProvider = Provider(
  (ref) => AuthRepository(
    apiClient: ref.watch(apiClientProvider),
    storage: ref.watch(storageProvider),
  ),
);

final pushNotificationServiceProvider = Provider(
  (_) => PushNotificationService(
    FirebaseMessaging.instance,
    FlutterLocalNotificationsPlugin(),
  ),
);

final driverSessionProvider =
    AsyncNotifierProvider<DriverSessionController, DriverDashboard?>(
      DriverSessionController.new,
    );

class DriverDashboard {
  const DriverDashboard({
    required this.user,
    required this.verificationStatus,
    required this.availabilityStatus,
    required this.availablePoints,
    required this.assignmentCount,
    this.address,
    this.dateOfBirth,
    this.rejectionReason,
  });

  final User user;
  final String verificationStatus;
  final String availabilityStatus;
  final int availablePoints;
  final int assignmentCount;
  final String? address;
  final String? dateOfBirth;
  final String? rejectionReason;
}

class DriverSessionController extends AsyncNotifier<DriverDashboard?> {
  @override
  Future<DriverDashboard?> build() async {
    final token = await ref.read(authRepositoryProvider).readToken();
    if (token == null || token.isEmpty) return null;
    try {
      final dashboard = await _loadDashboard();
      await _registerPushToken();
      return dashboard;
    } on ApiException catch (error) {
      if (error.kind == ApiErrorKind.unauthenticated) return null;
      rethrow;
    }
  }

  Future<void> login(String email, String password) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      final session = await ref
          .read(authRepositoryProvider)
          .login(email: email, password: password, deviceName: 'driver_app');
      if (session.user.role != UserRole.driver) {
        await ref.read(authRepositoryProvider).logout();
        throw const ApiException(
          kind: ApiErrorKind.forbidden,
          message: 'Akun ini bukan akun driver.',
          statusCode: 403,
        );
      }
      final dashboard = await _loadDashboard();
      await _registerPushToken();
      return dashboard;
    });
  }

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(_loadDashboard);
  }

  Future<void> refreshSilently() async {
    try {
      state = AsyncData(await _loadDashboard());
    } catch (_) {
      // Keep the last dashboard snapshot when a background refresh fails.
    }
  }

  Future<void> updateAvailability(bool available) async {
    await ref
        .read(apiClientProvider)
        .patch(
          '/driver/availability',
          data: {'status': available ? 'available' : 'unavailable'},
        );
    state = AsyncData(await _loadDashboard());
  }

  Future<void> updateProfile({
    required String name,
    required String phone,
    String? address,
    String? dateOfBirth,
  }) async {
    await ref
        .read(apiClientProvider)
        .patch(
          '/driver/profile',
          data: {
            'name': name,
            'phone': phone,
            'address': address,
            'date_of_birth': dateOfBirth,
          },
        );
    state = AsyncData(await _loadDashboard());
  }

  Future<void> logout() async {
    state = const AsyncLoading();
    await _unregisterPushToken();
    await ref.read(authRepositoryProvider).logout();
    state = const AsyncData(null);
  }

  Future<void> _registerPushToken() async {
    if (kIsWeb) return;
    try {
      await ref
          .read(pushNotificationServiceProvider)
          .initialize(
            onToken:
                (token) => ref
                    .read(apiClientProvider)
                    .post(
                      '/driver/device-tokens',
                      data: {'token': token, 'platform': 'android'},
                    ),
          );
    } catch (_) {
      // Push is helpful, but login/dashboard should not fail when FCM is unavailable.
    }
  }

  Future<void> _unregisterPushToken() async {
    if (kIsWeb) return;
    try {
      final messaging = FirebaseMessaging.instance;
      final token = await messaging.getToken();
      if (token != null && token.isNotEmpty) {
        await ref
            .read(apiClientProvider)
            .delete('/driver/device-tokens', data: {'token': token});
      }
      await messaging.deleteToken();
    } catch (_) {
      // Logout must still work even if FCM cleanup fails.
    }
  }

  Future<DriverDashboard> _loadDashboard() async {
    final api = ref.read(apiClientProvider);
    final profileResponse = await api.get('/driver/profile');
    final userJson = Map<String, dynamic>.from(profileResponse['data'] as Map);
    final user = User.fromJson(userJson);
    if (user.role != UserRole.driver) {
      throw const ApiException(
        kind: ApiErrorKind.forbidden,
        message: 'Sesi ini bukan milik driver.',
        statusCode: 403,
      );
    }
    final profile = Map<String, dynamic>.from(
      userJson['driver_profile'] as Map,
    );
    final assignmentResponse = await api.get(
      '/driver/assignments?scope=active&per_page=1',
    );
    final paginator = Map<String, dynamic>.from(
      assignmentResponse['data'] as Map,
    );

    return DriverDashboard(
      user: user,
      verificationStatus:
          profile['verification_status']?.toString() ?? 'unknown',
      availabilityStatus: profile['status']?.toString() ?? 'unknown',
      availablePoints: (profile['available_points'] as num?)?.toInt() ?? 0,
      assignmentCount: (paginator['total'] as num?)?.toInt() ?? 0,
      address: profile['address']?.toString(),
      dateOfBirth: profile['date_of_birth']?.toString(),
      rejectionReason: profile['rejection_reason']?.toString(),
    );
  }
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  if (!kIsWeb) {
    await Firebase.initializeApp();
    FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);
  }
  runApp(
    ProviderScope(
      overrides: [
        assignmentRepositoryProvider.overrideWith(
          (ref) => ApiAssignmentRepository(ref.watch(apiClientProvider)),
        ),
        walletRepositoryProvider.overrideWith(
          (ref) => ApiWalletRepository(ref.watch(apiClientProvider)),
        ),
        vehicleRepositoryProvider.overrideWith(
          (ref) => ApiVehicleRepository(ref.watch(apiClientProvider)),
        ),
        driverRegistrationRepositoryProvider.overrideWith(
          (ref) =>
              ApiDriverRegistrationRepository(ref.watch(apiClientProvider)),
        ),
        travelGroupRepositoryProvider.overrideWith(
          (ref) => ApiTravelGroupRepository(ref.watch(apiClientProvider)),
        ),
      ],
      child: const DriverApp(),
    ),
  );
}

class DriverApp extends ConsumerStatefulWidget {
  const DriverApp({super.key});

  @override
  ConsumerState<DriverApp> createState() => _DriverAppState();
}

class _DriverAppState extends ConsumerState<DriverApp> {
  @override
  void initState() {
    super.initState();
    if (!kIsWeb) {
      _initializePushHandlers();
      FirebaseMessaging.instance.getInitialMessage().then((message) {
        if (message != null) {
          _handleOpenMessage(message);
        }
      });
    }
  }

  Future<void> _initializePushHandlers() async {
    final pushService = ref.read(pushNotificationServiceProvider);
    await pushService.initializeNotifications();
    FirebaseMessaging.onMessage.listen((message) async {
      await pushService.showForegroundNotification(message);
      ref.read(driverSessionProvider.notifier).refreshSilently();
    });
    FirebaseMessaging.onMessageOpenedApp.listen(_handleOpenMessage);
  }

  void _handleOpenMessage(RemoteMessage message) {
    ref.read(driverSessionProvider.notifier).refreshSilently();
  }

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Offroad Driver',
    debugShowCheckedModeBanner: false,
    theme: ThemeData(
      colorScheme: ColorScheme.fromSeed(
        seedColor: DriverDesign.primary,
        primary: DriverDesign.primary,
        surface: Colors.white,
      ),
      useMaterial3: true,
      scaffoldBackgroundColor: DriverDesign.canvas,
      appBarTheme: const AppBarTheme(
        backgroundColor: DriverDesign.canvas,
        foregroundColor: DriverDesign.ink,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          color: DriverDesign.ink,
          fontSize: 20,
          fontWeight: FontWeight.w800,
        ),
      ),
      cardTheme: CardThemeData(
        color: Colors.white,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: DriverDesign.border),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 16,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: DriverDesign.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: DriverDesign.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: DriverDesign.primary, width: 1.5),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(0, 52),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          textStyle: const TextStyle(fontWeight: FontWeight.w800),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(0, 52),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          side: const BorderSide(color: DriverDesign.border),
          textStyle: const TextStyle(fontWeight: FontWeight.w800),
        ),
      ),
    ),
    home: const DriverAuthGate(),
  );
}

class DriverAuthGate extends ConsumerWidget {
  const DriverAuthGate({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(driverSessionProvider);
    return session.when(
      loading:
          () =>
              const Scaffold(body: Center(child: CircularProgressIndicator())),
      error:
          (error, _) => ErrorPage(
            message:
                error is ApiException ? error.message : 'Terjadi kesalahan.',
            onRetry: () => ref.invalidate(driverSessionProvider),
          ),
      data:
          (dashboard) =>
              dashboard == null
                  ? const DriverLoginPage()
                  : DriverShell(dashboard: dashboard),
    );
  }
}

class DriverLoginPage extends ConsumerStatefulWidget {
  const DriverLoginPage({super.key});

  @override
  ConsumerState<DriverLoginPage> createState() => _DriverLoginPageState();
}

class _DriverLoginPageState extends ConsumerState<DriverLoginPage> {
  late final TextEditingController emailController;
  final passwordController = TextEditingController();

  @override
  void initState() {
    super.initState();
    final config = ApiConfig.fromDartDefines();
    emailController = TextEditingController(
      text:
          kDebugMode && config.environment == ApiEnvironment.development
              ? 'driver1@offroad.test'
              : '',
    );
  }

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: LayoutBuilder(
        builder: (context, constraints) {
          final wide = constraints.maxWidth >= 850;
          final form = ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 430),
            child: Padding(
              padding: const EdgeInsets.all(28),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Container(
                    width: 52,
                    height: 52,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: DriverDesign.primary,
                      borderRadius: BorderRadius.circular(17),
                    ),
                    child: const Icon(
                      Icons.directions_car_filled_outlined,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 24),
                  const Text(
                    'Selamat datang kembali',
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.w900,
                      color: DriverDesign.ink,
                      letterSpacing: -.5,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Masuk untuk mengelola kesiapan, perjalanan, dan armada kamu.',
                    style: TextStyle(color: DriverDesign.muted, height: 1.5),
                  ),
                  const SizedBox(height: 28),
                  TextField(
                    controller: emailController,
                    keyboardType: TextInputType.emailAddress,
                    decoration: const InputDecoration(
                      labelText: 'Email',
                      prefixIcon: Icon(Icons.mail_outline),
                    ),
                  ),
                  const SizedBox(height: 14),
                  TextField(
                    controller: passwordController,
                    obscureText: true,
                    decoration: const InputDecoration(
                      labelText: 'Password',
                      prefixIcon: Icon(Icons.lock_outline),
                    ),
                    onSubmitted: (_) => _login(),
                  ),
                  const SizedBox(height: 22),
                  FilledButton(
                    onPressed: _login,
                    child: const Text('Masuk sebagai driver'),
                  ),
                  const SizedBox(height: 8),
                  TextButton(
                    onPressed:
                        () => Navigator.of(context).push<void>(
                          MaterialPageRoute(
                            builder: (_) => const DriverRegistrationPage(),
                          ),
                        ),
                    child: const Text('Belum punya akun? Daftar driver'),
                  ),
                ],
              ),
            ),
          );
          if (!wide) return SingleChildScrollView(child: Center(child: form));
          return Row(
            children: [
              Expanded(
                child: Container(
                  margin: const EdgeInsets.all(20),
                  padding: const EdgeInsets.all(44),
                  decoration: BoxDecoration(
                    color: DriverDesign.navy,
                    borderRadius: BorderRadius.circular(28),
                  ),
                  child: const Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        Icons.landscape_rounded,
                        color: DriverDesign.mint,
                        size: 54,
                      ),
                      SizedBox(height: 24),
                      Text(
                        'Setiap perjalanan dimulai dari kesiapan.',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 38,
                          fontWeight: FontWeight.w900,
                          height: 1.1,
                        ),
                      ),
                      SizedBox(height: 14),
                      Text(
                        'Satu ruang kerja untuk assignment, Travel Group, kendaraan, dokumen, dan poin driver.',
                        style: TextStyle(
                          color: Colors.white70,
                          fontSize: 16,
                          height: 1.5,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Expanded(
                child: SingleChildScrollView(child: Center(child: form)),
              ),
            ],
          );
        },
      ),
    ),
  );

  void _login() => ref
      .read(driverSessionProvider.notifier)
      .login(emailController.text.trim(), passwordController.text);
}

class DriverHomePage extends ConsumerWidget {
  const DriverHomePage({required this.dashboard, super.key});

  final DriverDashboard dashboard;

  @override
  Widget build(BuildContext context, WidgetRef ref) => Scaffold(
    appBar: AppBar(
      title: const Text('Dashboard Driver'),
      actions: [
        IconButton(
          tooltip: 'Keluar',
          onPressed: () => ref.read(driverSessionProvider.notifier).logout(),
          icon: const Icon(Icons.logout),
        ),
      ],
    ),
    body: RefreshIndicator(
      onRefresh: () => ref.read(driverSessionProvider.notifier).refresh(),
      child: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Text(
            'Halo, ${dashboard.user.name}',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 20),
          _StatusCard(label: 'Verifikasi', value: dashboard.verificationStatus),
          _StatusCard(
            label: 'Ketersediaan',
            value: dashboard.availabilityStatus,
          ),
          _StatusCard(
            label: 'Total assignment',
            value: '${dashboard.assignmentCount}',
          ),
          _StatusCard(
            label: 'Poin tersedia',
            value: '${dashboard.availablePoints} poin',
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed:
                () => Navigator.of(context).push<void>(
                  MaterialPageRoute(builder: (_) => const AssignmentListPage()),
                ),
            icon: const Icon(Icons.assignment_outlined),
            label: const Text('Lihat assignment'),
          ),
        ],
      ),
    ),
  );
}

class _StatusCard extends StatelessWidget {
  const _StatusCard({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) =>
      Card(child: ListTile(title: Text(label), trailing: Text(value)));
}

class ErrorPage extends StatelessWidget {
  const ErrorPage({required this.message, required this.onRetry, super.key});
  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: 16),
            FilledButton(onPressed: onRetry, child: const Text('Coba lagi')),
          ],
        ),
      ),
    ),
  );
}
