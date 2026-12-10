import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';

import '../../core/format.dart';
import '../../core/theme/app_colors.dart';
import '../../data/app_store.dart';
import '../../data/logic/who_standards.dart';
import '../../data/models/child.dart';
import '../../data/models/content.dart';

/// Status bar transparan dengan ikon putih, agar menyatu dengan header biru.
/// SystemUiOverlayStyle.light tidak dipakai karena menghitamkan bilah navigasi.
const onBlueOverlay = SystemUiOverlayStyle(
  statusBarColor: Colors.transparent,
  statusBarIconBrightness: Brightness.light,
  statusBarBrightness: Brightness.dark,
);

/// Status bar untuk layar tanpa header biru: ikon mengikuti tema.
SystemUiOverlayStyle plainOverlay(bool dark) => SystemUiOverlayStyle(
  statusBarColor: Colors.transparent,
  statusBarIconBrightness: dark ? Brightness.light : Brightness.dark,
  statusBarBrightness: dark ? Brightness.dark : Brightness.light,
);

/// Warna status yang tetap terbaca di mode terang dan gelap.
Color riskColor(BuildContext context) =>
    Theme.of(context).brightness == Brightness.dark
    ? const Color(0xFFFF8FB0)
    : AppColors.danger;

Color okColor(BuildContext context) =>
    Theme.of(context).brightness == Brightness.dark
    ? const Color(0xFF6EE7A0)
    : AppColors.success;

/// Deretan kartu anak untuk berpindah antar anak.
class ChildSelector extends StatelessWidget {
  const ChildSelector({
    super.key,
    required this.children,
    required this.selectedId,
    required this.onSelected,
  });
  final List<Child> children;
  final String selectedId;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          for (final c in children)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: Semantics(
                selected: c.id == selectedId,
                button: true,
                child: Card(
                  color: c.id == selectedId ? scheme.primaryContainer : null,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(12),
                    onTap: () => onSelected(c.id),
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            c.name,
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                          Text(
                            '${c.gender.label} • '
                            '${formatAge(c.ageMonths())}',
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Penanda bahwa isi halaman masih data contoh.
class SampleNotice extends StatelessWidget {
  const SampleNotice(this.text, {super.key});
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 12),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Icon(Icons.info_outline, size: 18),
        const SizedBox(width: 8),
        Expanded(
          child: Text(text, style: Theme.of(context).textTheme.bodySmall),
        ),
      ],
    ),
  );
}

class BookmarkButton extends ConsumerWidget {
  const BookmarkButton({super.key, required this.id, this.onImage = false});
  final String id;

  /// Diletakkan di atas gambar: putih berlatar gelap agar tetap terbaca.
  final bool onImage;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final saved = ref.watch(
      appStoreProvider.select((s) => s.bookmarks.contains(id)),
    );
    return IconButton(
      tooltip: saved ? 'Hapus dari simpanan' : 'Simpan',
      style: onImage
          ? IconButton.styleFrom(
              backgroundColor: Colors.black45,
              foregroundColor: Colors.white,
            )
          : null,
      icon: Icon(saved ? Icons.bookmark : Icons.bookmark_border),
      onPressed: () => ref.read(appStoreProvider.notifier).toggleBookmark(id),
    );
  }
}

/// Gambar konten dengan ukuran tetap supaya tata letak tidak bergeser saat dimuat.
/// Tanpa [label] dianggap hiasan oleh pembaca layar.
class ContentImage extends StatelessWidget {
  const ContentImage(
    this.asset, {
    super.key,
    this.width,
    this.height,
    this.aspectRatio,
    this.fit = BoxFit.cover,
    this.radius = 12,
    this.label,
  });
  final String asset;
  final double? width, height, aspectRatio;
  final BoxFit fit;
  final double radius;
  final String? label;

  @override
  Widget build(BuildContext context) {
    Widget image = Image.asset(
      asset,
      width: width ?? double.infinity,
      height: height ?? double.infinity,
      fit: fit,
      semanticLabel: label,
      excludeFromSemantics: label == null,
    );
    if (aspectRatio case final ratio?) {
      image = AspectRatio(aspectRatio: ratio, child: image);
    }
    return ClipRRect(borderRadius: BorderRadius.circular(radius), child: image);
  }
}

/// Ikon dari desain Figma di `assets/icons`. Tanpa [color], warna asli dipakai.
class AppIcon extends StatelessWidget {
  const AppIcon(this.name, {super.key, this.size = 24, this.color});
  final String name;
  final double size;
  final Color? color;

  @override
  Widget build(BuildContext context) => SvgPicture.asset(
    'assets/icons/$name.svg',
    width: size,
    height: size,
    colorFilter: switch (color) {
      final c? => ColorFilter.mode(c, BlendMode.srcIn),
      null => null,
    },
  );
}

/// Latar biru berlingkaran di kepala Beranda, Layanan, Belanja, dan Imunisasi.
Color headerBlue(BuildContext context) =>
    Theme.of(context).brightness == Brightness.dark
    ? const Color(0xFF223A75)
    : AppColors.primary;

/// Menahan pita biru di balik status bar, agar ikon putihnya tetap terbaca
/// saat header ikut tergulir.
class StatusBarStrip extends StatelessWidget {
  const StatusBarStrip({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) => Stack(
    children: [
      child,
      Positioned(
        top: 0,
        left: 0,
        right: 0,
        height: MediaQuery.paddingOf(context).top,
        child: AnnotatedRegion<SystemUiOverlayStyle>(
          value: onBlueOverlay,
          child: ColoredBox(color: headerBlue(context)),
        ),
      ),
    ],
  );
}

class BlueHeader extends StatelessWidget {
  const BlueHeader({super.key, required this.child, this.radius = 0});
  final Widget child;
  final double radius;

  @override
  Widget build(BuildContext context) {
    Widget circle(double size) => Container(
      width: size,
      height: size,
      decoration: const BoxDecoration(
        shape: BoxShape.circle,
        color: Color(0x262396FE),
      ),
    );
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: onBlueOverlay,
      child: ClipRRect(
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(radius)),
        child: ColoredBox(
          color: headerBlue(context),
          child: Stack(
            children: [
              Positioned(left: 49, top: 56, child: circle(100)),
              Positioned(left: 3, top: 130, child: circle(55)),
              Positioned(right: -30, top: 20, child: circle(90)),
              Padding(
                padding: EdgeInsets.only(
                  top: MediaQuery.paddingOf(context).top,
                ),
                child: DefaultTextStyle.merge(
                  style: const TextStyle(color: Colors.white),
                  child: child,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Judul bagian dengan tautan opsional di kanan.
class SectionTitle extends StatelessWidget {
  const SectionTitle(this.title, {super.key, this.action, this.onAction});
  final String title;
  final String? action;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(
        child: Text(
          title,
          style: Theme.of(
            context,
          ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600),
        ),
      ),
      if (action case final label?)
        TextButton(
          onPressed: onAction,
          child: Text(label, style: const TextStyle(fontSize: 12)),
        ),
    ],
  );
}

/// Carousel sampul artikel selebar hampir satu layar, judul di bawahnya.
class ArticleCarousel extends StatelessWidget {
  const ArticleCarousel({
    super.key,
    required this.articles,
    this.padding = EdgeInsets.zero,
  });
  final List<Article> articles;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    final width = (MediaQuery.sizeOf(context).width * .82).clamp(240.0, 320.0);
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: padding,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final a in articles)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: SizedBox(
                width: width,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Stack(
                      children: [
                        InkWell(
                          onTap: () => context.push('/artikel/${a.id}'),
                          child: switch (a.image) {
                            final image? => ContentImage(
                              image,
                              height: width / 2,
                              radius: 6,
                              label: a.title,
                            ),
                            null => Container(
                              height: width / 2,
                              decoration: BoxDecoration(
                                color: Theme.of(
                                  context,
                                ).colorScheme.primaryContainer,
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: const Center(
                                child: Icon(Icons.article_outlined, size: 40),
                              ),
                            ),
                          },
                        ),
                        Positioned(
                          top: 0,
                          right: 0,
                          child: BookmarkButton(id: a.id, onImage: true),
                        ),
                      ],
                    ),
                    InkWell(
                      onTap: () => context.push('/artikel/${a.id}'),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        child: Text(
                          a.title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Tombol kecil di dalam kartu ("Lihat", "Konfirmasi").
class SmallButton extends StatelessWidget {
  const SmallButton(
    this.label, {
    super.key,
    required this.onPressed,
    this.outlined = false,
  });
  final String label;
  final VoidCallback onPressed;
  final bool outlined;

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(6),
    );
    const size = Size(76, 32);
    // Diturunkan dari tema agar font aplikasi tetap terpakai.
    final text = Theme.of(context).textTheme.labelMedium?.copyWith(
      fontSize: 12,
      fontWeight: FontWeight.w500,
    );
    return outlined
        ? OutlinedButton(
            style: OutlinedButton.styleFrom(
              minimumSize: size,
              foregroundColor: primary,
              side: BorderSide(color: primary),
              shape: shape,
              textStyle: text,
            ),
            onPressed: onPressed,
            child: Text(label),
          )
        : FilledButton(
            style: FilledButton.styleFrom(
              minimumSize: size,
              backgroundColor: AppColors.accentBlue,
              foregroundColor: Colors.white,
              shape: shape,
              textStyle: text,
            ),
            onPressed: onPressed,
            child: Text(label),
          );
  }
}

/// Lima bintang penilaian.
class Stars extends StatelessWidget {
  const Stars(this.rating, {super.key, this.size = 18});
  final double rating;
  final double size;

  @override
  Widget build(BuildContext context) => Semantics(
    label: 'Penilaian ${formatNumber(rating)} dari 5',
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < 5; i++)
          Icon(
            rating >= i + .75
                ? Icons.star
                : rating >= i + .25
                ? Icons.star_half
                : Icons.star_border,
            size: size,
            color: AppColors.star,
          ),
      ],
    ),
  );
}

/// Logo Gemas beserta namanya.
class GemasWordmark extends StatelessWidget {
  const GemasWordmark({super.key});

  @override
  Widget build(BuildContext context) => Row(
    mainAxisAlignment: MainAxisAlignment.center,
    children: [
      Image.asset(
        'assets/images/logo.png',
        height: 52,
        excludeFromSemantics: true,
      ),
      const SizedBox(width: 6),
      Text(
        'Gemas',
        style: TextStyle(
          fontSize: 28,
          fontWeight: FontWeight.w700,
          color: Theme.of(context).colorScheme.primary,
        ),
      ),
    ],
  );
}

/// AppBar biru yang menyambung ke [BlueHeader] di bawahnya.
AppBar blueAppBar(String title, {List<Widget>? actions}) => AppBar(
  backgroundColor: AppColors.primary,
  foregroundColor: Colors.white,
  scrolledUnderElevation: 0,
  systemOverlayStyle: onBlueOverlay,
  title: Text(title, style: const TextStyle(color: Colors.white)),
  actions: actions,
);

/// Teks di kiri dan tombol di kanan; pada huruf besar tombol pindah ke bawah
/// agar keduanya tidak saling desak.
class TextWithAction extends StatelessWidget {
  const TextWithAction({
    super.key,
    required this.text,
    required this.action,
    this.alignment = CrossAxisAlignment.center,
  });
  final Widget text, action;
  final CrossAxisAlignment alignment;

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.textScalerOf(context).scale(14) > 18) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [text, const SizedBox(height: 8), action],
      );
    }
    return Row(
      crossAxisAlignment: alignment,
      children: [
        Expanded(child: text),
        const SizedBox(width: 8),
        action,
      ],
    );
  }
}

/// Meminta orang tua memeriksa tinggi yang tidak wajar untuk usianya sebelum
/// disimpan. Mengembalikan true bila boleh lanjut menyimpan.
Future<bool> confirmHeight(
  BuildContext context,
  Child child,
  Measurement m,
) async {
  final usual = WhoStandards.unusualHeight(child, m);
  if (usual == null) return true;
  final gender = child.gender == Gender.male ? 'laki-laki' : 'perempuan';
  final age = formatAge(child.ageMonths(m.date));
  final ok = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text('Periksa tinggi badan'),
      content: Text(
        'Tinggi ${formatNumber(m.heightCm)} cm sangat jauh dari kebanyakan '
        'anak $gender usia $age (umumnya ${usual.low.round()}–'
        '${usual.high.round()} cm). Periksa lagi angka tinggi dan tanggal '
        'lahirnya.',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: const Text('Periksa lagi'),
        ),
        TextButton(
          onPressed: () => Navigator.pop(context, true),
          child: const Text('Sudah benar'),
        ),
      ],
    ),
  );
  return ok ?? false;
}
