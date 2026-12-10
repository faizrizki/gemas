import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_colors.dart';
import '../../data/app_store.dart';
import '../../data/demo.dart';
import '../shared/widgets.dart';

const _pages = [
  (
    'onboarding_keluarga',
    'Selamat Datang',
    'Solusi tepat ayah bunda untuk tumbuh kembang si kecil dengan gizi yang seimbang',
  ),
  (
    'onboarding_hamil',
    'Periksa kehamilan demi masa depan',
    'Aplikasi Gemas hadir membantu para bunda untuk mendapatkan edukasi tentang kehamilan',
  ),
  (
    'onboarding_imunisasi',
    'Imunisasi & Vaksin',
    'Berikan imunisasi dan vaksin sesuai jadwal agar si kecil terhindar dari penyakit',
  ),
];

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final _controller = PageController();
  var _page = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _finish({required bool addChild}) async {
    await ref.read(appStoreProvider.notifier).finishOnboarding();
    if (!mounted) return;
    final router = GoRouter.of(context);
    router.go('/home');
    if (addChild) router.push('/anak/baru');
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final onBlue = _page == 0;
    final accent = onBlue ? Colors.white : scheme.primary;
    final last = _page == _pages.length - 1;
    // Demo sudah berisi data contoh, jadi langsung ke Beranda.
    final demo = ref.watch(demoProvider);
    Widget circle(double size) => IgnorePointer(
      child: Container(
        width: size,
        height: size,
        decoration: const BoxDecoration(
          shape: BoxShape.circle,
          color: Color(0x40FFFFFF),
        ),
      ),
    );

    final page = Scaffold(
      backgroundColor: onBlue ? AppColors.primary : null,
      body: Stack(
        children: [
          if (onBlue) ...[
            Positioned(right: -33, top: -33, child: circle(130)),
            Positioned(left: -40, bottom: -22, child: circle(120)),
          ],
          SafeArea(
            child: Column(
              children: [
                Expanded(
                  child: PageView(
                    controller: _controller,
                    onPageChanged: (i) => setState(() => _page = i),
                    children: [
                      for (final (i, (image, title, body)) in _pages.indexed)
                        Center(
                          child: SingleChildScrollView(
                            padding: const EdgeInsets.fromLTRB(42, 16, 42, 16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                if (i > 0) ...[
                                  const GemasWordmark(),
                                  const SizedBox(height: 32),
                                ],
                                Image.asset(
                                  'assets/images/$image.png',
                                  height: 270,
                                  excludeFromSemantics: true,
                                ),
                                const SizedBox(height: 48),
                                Text(
                                  title,
                                  style: TextStyle(
                                    color: i == 0 ? Colors.white : accent,
                                    fontSize: 30,
                                    height: 1.4,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  body,
                                  textAlign: TextAlign.justify,
                                  style: TextStyle(
                                    color: i == 0 ? Colors.white : accent,
                                    fontSize: 16,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 42),
                  child: Semantics(
                    label: 'Halaman ${_page + 1} dari ${_pages.length}',
                    child: Row(
                      children: [
                        for (var i = 0; i < _pages.length; i++)
                          AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            width: i == _page ? 30 : 10,
                            height: i == _page ? 5 : 10,
                            margin: const EdgeInsets.only(left: 5, right: 7),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(5),
                              color: i == _page
                                  ? accent
                                  : const Color(0xFFB2B2B2),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(47, 32, 43, 32),
                  child: Column(
                    children: [
                      FilledButton(
                        style: onBlue
                            ? FilledButton.styleFrom(
                                backgroundColor: Colors.white,
                                foregroundColor: AppColors.primary,
                              )
                            : null,
                        onPressed: last
                            ? () => _finish(addChild: !demo)
                            : () => _controller.nextPage(
                                duration: const Duration(milliseconds: 250),
                                curve: Curves.easeOut,
                              ),
                        child: Text(
                          !last
                              ? 'Selanjutnya'
                              : demo
                              ? 'Lihat Demo'
                              : 'Tambah Data Anak',
                        ),
                      ),
                      if (last && !demo) ...[
                        const SizedBox(height: 8),
                        OutlinedButton(
                          onPressed: () => _finish(addChild: false),
                          child: const Text('Lewati dulu'),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
    // Selalu dibungkus: struktur yang berubah akan mengulang PageView dari awal.
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: onBlue
          ? onBlueOverlay
          : plainOverlay(Theme.of(context).brightness == Brightness.dark),
      child: page,
    );
  }
}
