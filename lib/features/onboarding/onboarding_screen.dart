import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_colors.dart';
import '../../data/app_store.dart';
import '../../data/demo.dart';

const _pages = [
  (
    'onboarding_keluarga',
    'Selamat Datang',
    'Solusi tepat ayah bunda untuk tumbuh kembang si kecil dengan gizi yang seimbang',
  ),
  (
    'onboarding_hamil',
    'Edukasi Kehamilan',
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

    return Scaffold(
      backgroundColor: onBlue ? AppColors.primary : null,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: PageView(
                controller: _controller,
                onPageChanged: (i) => setState(() => _page = i),
                children: [
                  for (final (image, title, body) in _pages)
                    Center(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          children: [
                            Image.asset(
                              'assets/images/$image.png',
                              height: 260,
                              excludeFromSemantics: true,
                            ),
                            const SizedBox(height: 24),
                            Text(
                              title,
                              textAlign: TextAlign.center,
                              style: Theme.of(context).textTheme.headlineSmall
                                  ?.copyWith(
                                    color: accent,
                                    fontWeight: FontWeight.w600,
                                  ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              body,
                              textAlign: TextAlign.center,
                              style: TextStyle(color: accent),
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),
            Semantics(
              label: 'Halaman ${_page + 1} dari ${_pages.length}',
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  for (var i = 0; i < _pages.length; i++)
                    Container(
                      width: 8,
                      height: 8,
                      margin: const EdgeInsets.symmetric(horizontal: 4),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: i == _page ? accent : Colors.grey,
                      ),
                    ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(24),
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
    );
  }
}
