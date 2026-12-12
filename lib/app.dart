import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'core/theme/app_theme.dart';
import 'data/app_store.dart';
import 'data/demo.dart';
import 'data/reminder_scheduler.dart';
import 'features/chat/chat_screen.dart';
import 'features/growth/growth_screen.dart';
import 'features/shared/widgets.dart';
import 'features/growth/measurement_form_screen.dart';
import 'features/immunization/immunization_screen.dart';
import 'features/notifications/notifications_screen.dart';
import 'features/education/content_screens.dart';
import 'features/education/education_screen.dart';
import 'features/home/home_screen.dart';
import 'features/onboarding/onboarding_screen.dart';
import 'features/profile/child_detail_screen.dart';
import 'features/profile/child_form_screen.dart';
import 'features/services/places.dart';
import 'features/services/services_screen.dart';
import 'features/settings/privacy_screen.dart';
import 'features/settings/settings_screen.dart';
import 'features/shop/checkout_screens.dart';
import 'features/shop/shop_screen.dart';
import 'features/shell/demo_frame.dart';
import 'features/shell/main_shell.dart';

final routerProvider = Provider<GoRouter>((ref) {
  StatefulShellBranch branch(String path, Widget screen) => StatefulShellBranch(
    routes: [GoRoute(path: path, builder: (_, _) => screen)],
  );

  final router = GoRouter(
    initialLocation: ref.read(appStoreProvider).onboarded
        ? '/home'
        : '/onboarding',
    routes: [
      GoRoute(path: '/onboarding', builder: (_, _) => const OnboardingScreen()),
      StatefulShellRoute.indexedStack(
        builder: (_, _, shell) => MainShell(shell: shell),
        branches: [
          branch('/home', const HomeScreen()),
          branch('/layanan', const ServicesScreen()),
          branch('/edukasi', const EducationScreen()),
          branch('/belanja', const ShopScreen()),
        ],
      ),
      GoRoute(
        path: '/notifikasi',
        builder: (_, _) => const NotificationsScreen(),
      ),
      GoRoute(
        path: '/artikel/:id',
        builder: (_, s) => ArticleScreen(id: s.pathParameters['id']!),
      ),
      GoRoute(
        path: '/resep/:id',
        builder: (_, s) => RecipeScreen(id: s.pathParameters['id']!),
      ),
      GoRoute(path: '/chatbot', builder: (_, _) => const ChatScreen()),
      GoRoute(
        path: '/posyandu',
        builder: (_, _) => const PosyanduListScreen(),
        routes: [
          GoRoute(
            path: ':id',
            builder: (_, s) =>
                PosyanduDetailScreen(id: s.pathParameters['id']!),
          ),
        ],
      ),
      GoRoute(
        path: '/dokter/:id',
        builder: (_, s) => DoctorDetailScreen(id: s.pathParameters['id']!),
      ),
      GoRoute(
        path: '/produk/:id',
        builder: (_, s) => ProductScreen(id: s.pathParameters['id']!),
      ),
      GoRoute(path: '/keranjang', builder: (_, _) => const CartScreen()),
      GoRoute(
        path: '/checkout',
        builder: (_, s) =>
            CheckoutScreen(buyNowId: s.uri.queryParameters['beli']),
      ),
      GoRoute(path: '/pesanan', builder: (_, _) => const OrdersScreen()),
      GoRoute(path: '/anak/baru', builder: (_, _) => const ChildFormScreen()),
      GoRoute(
        path: '/anak/:id',
        builder: (_, s) => ChildDetailScreen(id: s.pathParameters['id']!),
        routes: [
          GoRoute(
            path: 'ubah',
            builder: (_, s) => ChildFormScreen(id: s.pathParameters['id']),
          ),
          GoRoute(
            path: 'grafik',
            builder: (_, s) => GrowthScreen(id: s.pathParameters['id']!),
          ),
          GoRoute(
            path: 'ukur',
            builder: (_, s) => MeasurementFormScreen(
              childId: s.pathParameters['id']!,
              measurementId: s.uri.queryParameters['m'],
            ),
          ),
          GoRoute(
            path: 'imunisasi',
            builder: (_, s) => ImmunizationScreen(id: s.pathParameters['id']!),
          ),
        ],
      ),
      GoRoute(
        path: '/pengaturan',
        builder: (_, _) => const SettingsScreen(),
        routes: [
          GoRoute(path: 'faq', builder: (_, _) => const FaqScreen()),
          GoRoute(path: 'privasi', builder: (_, _) => const PrivacyScreen()),
          GoRoute(path: 'tentang', builder: (_, _) => const AboutScreen()),
        ],
      ),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
});

class GemasApp extends ConsumerStatefulWidget {
  const GemasApp({super.key});

  @override
  ConsumerState<GemasApp> createState() => _GemasAppState();
}

class _GemasAppState extends ConsumerState<GemasApp> {
  @override
  void initState() {
    super.initState();
    final scheduler = ref.read(reminderSchedulerProvider);
    scheduler.onOpen = _openReminder;
    final launch = scheduler.launchChildId;
    if (launch != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _openReminder(launch);
      });
    }
  }

  /// Ketukan notifikasi membuka jadwal imunisasi anak yang diingatkan.
  void _openReminder(String childId) {
    if (ref.read(appStoreProvider).childById(childId) == null) return;
    ref.read(routerProvider).push('/anak/$childId/imunisasi');
  }

  @override
  Widget build(BuildContext context) {
    ref.watch(reminderSyncProvider);
    final dark = ref.watch(appStoreProvider.select((s) => s.darkMode));
    final large = ref.watch(appStoreProvider.select((s) => s.largeFont));

    final demo = ref.watch(demoProvider);

    return MaterialApp.router(
      title: 'Gemas',
      debugShowCheckedModeBanner: false,
      theme: buildTheme(dark: dark, largeFont: large),
      locale: const Locale('id'),
      supportedLocales: const [Locale('id')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      routerConfig: ref.watch(routerProvider),
      // Di komputer, deretan horizontal juga bisa digeser dengan mouse.
      scrollBehavior: demo
          ? const MaterialScrollBehavior().copyWith(
              dragDevices: PointerDeviceKind.values.toSet(),
            )
          : null,
      builder: (context, child) {
        var app = child!;
        if (large) {
          // "Font Lebih Besar": +4 pt pada teks isi, di atas pengaturan sistem.
          final mq = MediaQuery.of(context);
          final system = mq.textScaler.scale(14) / 14;
          app = MediaQuery(
            data: mq.copyWith(
              textScaler: TextScaler.linear(system * (14 + 4) / 14),
            ),
            child: app,
          );
        }
        // Ikon status bar bawaan mengikuti tema; layar berheader biru
        // menggantinya sendiri.
        app = AnnotatedRegion<SystemUiOverlayStyle>(
          value: plainOverlay(dark),
          child: app,
        );
        return demo ? DemoFrame(child: app) : app;
      },
    );
  }
}
