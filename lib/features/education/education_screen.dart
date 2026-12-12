import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_colors.dart';
import '../../data/app_store.dart';
import '../../data/mock/mock_data.dart';
import '../../data/models/content.dart';
import '../../data/voice.dart';
import '../shared/widgets.dart';

enum EducationTab {
  semua('Semua'),
  artikel('Artikel'),
  resep('Resep'),
  video('Video');

  const EducationTab(this.label);
  final String label;
}

/// Tab yang aktif; Beranda mengubahnya sebelum membuka Edukasi.
class EducationTabNotifier extends Notifier<EducationTab> {
  @override
  EducationTab build() => EducationTab.semua;

  void select(EducationTab tab) => state = tab;
}

final educationTabProvider =
    NotifierProvider<EducationTabNotifier, EducationTab>(
      EducationTabNotifier.new,
    );

class EducationScreen extends ConsumerStatefulWidget {
  const EducationScreen({super.key});

  @override
  ConsumerState<EducationScreen> createState() => _EducationScreenState();
}

class _EducationScreenState extends ConsumerState<EducationScreen> {
  final _search = TextEditingController();
  late final Voice _voice = ref.read(voiceProvider);
  var _listening = false;
  var _savedOnly = false;

  @override
  void dispose() {
    if (_listening) _voice.stopListening();
    _search.dispose();
    super.dispose();
  }

  Future<void> _toggleMic() async {
    if (_listening) return _voice.stopListening();
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _listening = true);
    final ok = await _voice.listen(
      onText: (text) {
        if (mounted) setState(() => _search.text = text);
      },
      onDone: () {
        if (mounted) setState(() => _listening = false);
      },
    );
    if (ok || !mounted) return;
    setState(() => _listening = false);
    messenger.showSnackBar(
      const SnackBar(
        content: Text(
          'Pencarian suara tidak tersedia. Periksa izin mikrofon di Setelan '
          'HP, atau ketik kata yang dicari.',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final tab = ref.watch(educationTabProvider);
    final bookmarks = ref.watch(appStoreProvider.select((s) => s.bookmarks));
    final query = _search.text.trim().toLowerCase();

    bool matches(String id, String text) =>
        (!_savedOnly || bookmarks.contains(id)) &&
        (query.isEmpty || text.toLowerCase().contains(query));

    final articles = articleList
        .where((a) => matches(a.id, '${a.title} ${a.body.join(' ')}'))
        .toList();
    final recipes = recipeList
        .where(
          (r) => matches(
            r.id,
            '${r.title} ${r.summary} ${r.ingredients.join(' ')}',
          ),
        )
        .toList();
    final videos = videoList.where((v) => matches(v.id, v.title)).toList();

    bool show(EducationTab t) => tab == EducationTab.semua || tab == t;
    final empty =
        (!show(EducationTab.artikel) || articles.isEmpty) &&
        (!show(EducationTab.resep) || recipes.isEmpty) &&
        (!show(EducationTab.video) || videos.isEmpty);
    final theme = Theme.of(context);
    final primary = theme.colorScheme.primary;
    const side = EdgeInsets.symmetric(horizontal: 24);

    List<Widget> section(
      String title,
      String subtitle,
      EducationTab target,
      Widget content,
    ) => [
      const SizedBox(height: 16),
      Padding(
        padding: const EdgeInsets.only(left: 24, right: 12),
        child: SectionTitle(
          title,
          action: tab == EducationTab.semua ? 'Lihat Semua' : null,
          onAction: () =>
              ref.read(educationTabProvider.notifier).select(target),
        ),
      ),
      Padding(
        padding: side,
        child: Text(subtitle, style: theme.textTheme.bodySmall),
      ),
      const SizedBox(height: 8),
      content,
    ];

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.only(top: 12, bottom: 16),
          children: [
            Padding(
              padding: const EdgeInsets.only(left: 24, right: 12),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Bersama Tambah Pengetahuan',
                          style: TextStyle(
                            color: primary,
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const Text(
                          'Temukan beragam informasi bermanfaat, kebutuhan '
                          'nutrisi anak dan topik lainnya',
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: _savedOnly
                        ? 'Tampilkan semua'
                        : 'Hanya yang disimpan',
                    icon: Icon(
                      _savedOnly ? Icons.bookmarks : Icons.bookmarks_outlined,
                    ),
                    onPressed: () => setState(() => _savedOnly = !_savedOnly),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Padding(
              padding: side,
              child: TextField(
                controller: _search,
                onChanged: (_) => setState(() {}),
                textInputAction: TextInputAction.search,
                decoration: InputDecoration(
                  hintText: 'Cari video, resep dan lainnya',
                  fillColor: theme.brightness == Brightness.dark
                      ? Colors.white10
                      : const Color(0xFFEDEDED),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: BorderSide.none,
                  ),
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: IconButton(
                    tooltip: _listening
                        ? 'Berhenti mendengarkan'
                        : 'Cari suara',
                    icon: Icon(_listening ? Icons.stop_circle : Icons.mic),
                    onPressed: _toggleMic,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),
            _Tabs(
              selected: tab,
              onSelected: ref.read(educationTabProvider.notifier).select,
            ),
            if (empty)
              Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                  _savedOnly && query.isEmpty
                      ? 'Belum ada yang disimpan.'
                      : 'Tidak ada yang cocok.',
                  textAlign: TextAlign.center,
                ),
              ),
            if (show(EducationTab.artikel) && articles.isNotEmpty) ...[
              const SizedBox(height: 12),
              if (tab == EducationTab.artikel)
                Padding(
                  padding: const EdgeInsets.only(left: 24, right: 12),
                  child: Column(
                    children: [for (final a in articles) _ArticleRow(a: a)],
                  ),
                )
              else
                ArticleCarousel(
                  articles: query.isEmpty && !_savedOnly
                      ? articles.take(6).toList()
                      : articles,
                  padding: const EdgeInsets.only(left: 24, right: 16),
                ),
            ],
            if (show(EducationTab.resep) && recipes.isNotEmpty)
              ...section(
                'Tumbuh Bersama Rasa',
                'Inspirasi MPASI Sehat untuk Pertumbuhan Si Kecil.',
                EducationTab.resep,
                Padding(
                  padding: const EdgeInsets.only(left: 24, right: 12),
                  child: Column(
                    children: [for (final r in recipes) _RecipeRow(recipe: r)],
                  ),
                ),
              ),
            if (show(EducationTab.video) && videos.isNotEmpty)
              ...section(
                'Rekomendasi untuk Anda',
                'Temukan beragam video edukatif yang menarik di sini!',
                EducationTab.video,
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.only(left: 24, right: 16),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [for (final v in videos) _VideoTile(video: v)],
                  ),
                ),
              ),
            const Padding(
              padding: side,
              child: SampleNotice(
                'Isi di halaman ini masih contoh dan belum ditinjau tenaga '
                'kesehatan.',
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Baris tab bergaris bawah seperti pada desain.
class _Tabs extends StatelessWidget {
  const _Tabs({required this.selected, required this.onSelected});
  final EducationTab selected;
  final ValueChanged<EducationTab> onSelected;

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;
    return Row(
      children: [
        for (final t in EducationTab.values)
          Expanded(
            child: Semantics(
              selected: t == selected,
              button: true,
              child: InkWell(
                onTap: () => onSelected(t),
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  decoration: BoxDecoration(
                    border: Border(
                      bottom: BorderSide(
                        width: 2,
                        color: t == selected ? primary : AppColors.divider,
                      ),
                    ),
                  ),
                  child: Text(
                    t.label,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: t == selected
                          ? FontWeight.w600
                          : FontWeight.w400,
                      color: t == selected ? primary : null,
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _RecipeRow extends StatelessWidget {
  const _RecipeRow({required this.recipe});
  final Recipe recipe;

  @override
  Widget build(BuildContext context) {
    final small = Theme.of(context).textTheme.bodySmall;
    return InkWell(
      onTap: () => context.push('/resep/${recipe.id}'),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            switch (recipe.image) {
              final image? => ContentImage(
                image,
                width: 85,
                height: 85,
                radius: 8,
              ),
              null => const SizedBox.square(
                dimension: 85,
                child: Icon(Icons.restaurant_menu, size: 32),
              ),
            },
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    recipe.title,
                    style: const TextStyle(
                      height: 1.2,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    recipe.summary,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: small,
                  ),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          '${recipe.minutes} Menit • '
                          'Umur ${recipe.minAgeMonths} Bulan',
                          style: small?.copyWith(fontWeight: FontWeight.w600),
                        ),
                      ),
                      BookmarkButton(id: recipe.id),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ArticleRow extends StatelessWidget {
  const _ArticleRow({required this.a});
  final Article a;

  @override
  Widget build(BuildContext context) {
    final small = Theme.of(context).textTheme.bodySmall;
    return InkWell(
      onTap: () => context.push('/artikel/${a.id}'),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            switch (a.image) {
              final image? => ContentImage(
                image,
                width: 85,
                height: 85,
                radius: 8,
              ),
              null => const SizedBox.square(
                dimension: 85,
                child: Icon(Icons.article_outlined, size: 32),
              ),
            },
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    a.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      height: 1.2,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    a.body.first,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: small,
                  ),
                  Row(
                    children: [
                      Expanded(child: Text(a.date, style: small)),
                      BookmarkButton(id: a.id),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _VideoTile extends StatelessWidget {
  const _VideoTile({required this.video});
  final VideoItem video;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(right: 8),
    child: Semantics(
      label: '${video.title}. Video belum tersedia',
      child: ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: SizedBox(
          width: 126,
          height: 219,
          child: Stack(
            fit: StackFit.expand,
            children: [
              ContentImage(video.image, radius: 0),
              Positioned(
                left: 8,
                bottom: 8,
                child: Text(
                  video.date,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    shadows: [Shadow(blurRadius: 4)],
                  ),
                ),
              ),
              Positioned(
                top: 0,
                right: 0,
                child: BookmarkButton(id: video.id, onImage: true),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
