import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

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
    final heading = Theme.of(
      context,
    ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600);

    List<Widget> section(String title, String subtitle, List<Widget> items) => [
      const SizedBox(height: 16),
      Text(title, style: heading),
      Text(subtitle),
      const SizedBox(height: 8),
      ...items,
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Edukasi'),
        actions: [
          IconButton(
            tooltip: _savedOnly ? 'Tampilkan semua' : 'Hanya yang disimpan',
            icon: Icon(_savedOnly ? Icons.bookmark : Icons.bookmark_border),
            onPressed: () => setState(() => _savedOnly = !_savedOnly),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextField(
            controller: _search,
            onChanged: (_) => setState(() {}),
            textInputAction: TextInputAction.search,
            decoration: InputDecoration(
              hintText: 'Cari artikel, resep dan lainnya',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: IconButton(
                tooltip: _listening ? 'Berhenti mendengarkan' : 'Cari suara',
                icon: Icon(_listening ? Icons.stop_circle : Icons.mic),
                onPressed: _toggleMic,
              ),
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: [
              for (final t in EducationTab.values)
                ChoiceChip(
                  label: Text(t.label),
                  selected: tab == t,
                  onSelected: (_) =>
                      ref.read(educationTabProvider.notifier).select(t),
                ),
            ],
          ),
          const SampleNotice(
            'Isi di halaman ini masih contoh dan belum ditinjau tenaga '
            'kesehatan.',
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
          if (show(EducationTab.video) && videos.isNotEmpty)
            ...section('Rekomendasi Video', 'Video edukasi singkat', [
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [for (final v in videos) _VideoTile(video: v)],
                ),
              ),
            ]),
          if (show(EducationTab.artikel) && articles.isNotEmpty)
            ...section('Artikel Pilihan', 'Informasi bermanfaat dan terkini', [
              for (final a in articles)
                ArticleCard(
                  article: a,
                  trailing: BookmarkButton(id: a.id),
                  onTap: () => context.push('/artikel/${a.id}'),
                ),
            ]),
          if (show(EducationTab.resep) && recipes.isNotEmpty)
            ...section(
              'Tumbuh Bersama Rasa',
              'Inspirasi MPASI untuk si kecil',
              [
                for (final r in recipes)
                  _ContentCard(
                    id: r.id,
                    image: r.image,
                    title: r.title,
                    subtitle:
                        '${r.minutes} menit • Mulai ${r.minAgeMonths} bulan',
                    path: '/resep/${r.id}',
                  ),
              ],
            ),
        ],
      ),
    );
  }
}

class _ContentCard extends StatelessWidget {
  const _ContentCard({
    required this.id,
    required this.image,
    required this.title,
    required this.subtitle,
    required this.path,
  });
  final String id, title, subtitle, path;
  final String? image;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Card(
      child: ListTile(
        leading: switch (image) {
          final image? => ContentImage(image, width: 56, height: 56),
          null => const SizedBox(width: 56, child: Icon(Icons.restaurant_menu)),
        },
        title: Text(title),
        subtitle: Text(subtitle),
        trailing: BookmarkButton(id: id),
        onTap: () => context.push(path),
      ),
    ),
  );
}

class _VideoTile extends StatelessWidget {
  const _VideoTile({required this.video});
  final VideoItem video;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: 160,
    child: Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Stack(
            children: [
              ContentImage(video.image, aspectRatio: 9 / 16, radius: 0),
              Positioned(
                top: 0,
                right: 0,
                child: IconButtonTheme(
                  data: IconButtonThemeData(
                    style: IconButton.styleFrom(
                      backgroundColor: Colors.black54,
                      foregroundColor: Colors.white,
                    ),
                  ),
                  child: BookmarkButton(id: video.id),
                ),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.all(8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(video.title),
                Text(
                  'Video belum tersedia',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}
