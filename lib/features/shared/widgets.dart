import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/format.dart';
import '../../core/theme/app_colors.dart';
import '../../data/app_store.dart';
import '../../data/models/child.dart';
import '../../data/models/content.dart';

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
  const BookmarkButton({super.key, required this.id});
  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final saved = ref.watch(
      appStoreProvider.select((s) => s.bookmarks.contains(id)),
    );
    return IconButton(
      tooltip: saved ? 'Hapus dari simpanan' : 'Simpan',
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

/// Kartu artikel dengan gambar sampul bila ada.
class ArticleCard extends StatelessWidget {
  const ArticleCard({
    super.key,
    required this.article,
    required this.onTap,
    this.trailing,
  });
  final Article article;
  final VoidCallback onTap;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Column(
          children: [
            if (article.image case final image?)
              ContentImage(image, height: 180, radius: 0),
            ListTile(
              leading: article.image == null
                  ? const Icon(Icons.article_outlined)
                  : null,
              title: Text(article.title),
              subtitle: Text(article.date),
              trailing: trailing,
            ),
          ],
        ),
      ),
    ),
  );
}
