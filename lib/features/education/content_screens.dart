import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_colors.dart';
import '../../data/mock/mock_data.dart';
import '../../data/voice.dart';
import '../shared/widgets.dart';

const _titleStyle = TextStyle(fontSize: 18, fontWeight: FontWeight.w600);

class ArticleScreen extends StatelessWidget {
  const ArticleScreen({super.key, required this.id});
  final String id;

  @override
  Widget build(BuildContext context) {
    final a = articleList.where((e) => e.id == id).firstOrNull;
    if (a == null) return const NotFoundScreen();
    return _Reader(
      appBarTitle: 'Artikel',
      id: a.id,
      spoken: [a.title, ...a.body],
      header: [
        if (a.image case final image?) ...[
          ContentImage(image, height: 180, radius: 8),
          const SizedBox(height: 12),
        ],
        Text(a.title, style: _titleStyle),
        const SizedBox(height: 8),
        Text(
          'Terakhir diperbarui: ${a.date}\nDitulis oleh: ${a.author}',
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ],
      children: [
        for (final p in a.body)
          Padding(padding: const EdgeInsets.only(bottom: 12), child: Text(p)),
        const SampleNotice(
          'Artikel contoh, belum ditinjau tenaga kesehatan. Konsultasikan '
          'kondisi anak Anda ke dokter atau posyandu.',
        ),
      ],
    );
  }
}

class RecipeScreen extends StatelessWidget {
  const RecipeScreen({super.key, required this.id});
  final String id;

  @override
  Widget build(BuildContext context) {
    final r = recipeList.where((e) => e.id == id).firstOrNull;
    if (r == null) return const NotFoundScreen();
    final theme = Theme.of(context);
    final steps = [for (final (i, s) in r.steps.indexed) '${i + 1}. $s'];

    return _Reader(
      appBarTitle: 'MPASI',
      id: r.id,
      spoken: [r.title, r.summary, 'Bahan', ...r.ingredients, ...steps],
      header: [
        if (r.image case final image?) ...[
          ContentImage(image, height: 200, radius: 8, label: 'Foto ${r.title}'),
          const SizedBox(height: 12),
        ],
        Text(r.title, style: _titleStyle),
        const SizedBox(height: 8),
        Text(
          'Estimasi Pembuatan: ${r.minutes} Menit\n'
          'Umur: ${r.minAgeMonths} Bulan',
          style: theme.textTheme.bodySmall,
        ),
      ],
      children: [
        Text(r.summary),
        const SizedBox(height: 16),
        Text('Bahan - Bahan', style: theme.textTheme.titleSmall),
        for (final i in r.ingredients) Text('• $i'),
        const SizedBox(height: 16),
        Text('Cara Membuat', style: theme.textTheme.titleSmall),
        for (final (i, s) in steps.indexed) ...[
          Padding(padding: const EdgeInsets.only(top: 8), child: Text(s)),
          if (i < r.stepImages.length)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final image in r.stepImages[i])
                    ContentImage(image, width: 128, height: 96),
                ],
              ),
            ),
        ],
        const SampleNotice(
          'Resep contoh, belum ditinjau ahli gizi. Perhatikan alergi dan '
          'kesiapan makan anak.',
        ),
      ],
    );
  }
}

class NotFoundScreen extends StatelessWidget {
  const NotFoundScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(),
    body: const Center(child: Text('Konten tidak ditemukan.')),
  );
}

/// Halaman baca dengan tombol simpan dan pembaca suara.
class _Reader extends ConsumerStatefulWidget {
  const _Reader({
    required this.appBarTitle,
    required this.id,
    required this.spoken,
    required this.header,
    required this.children,
  });
  final String appBarTitle, id;
  final List<String> spoken;

  /// Bagian di atas baris tombol simpan dan suara.
  final List<Widget> header;
  final List<Widget> children;

  @override
  ConsumerState<_Reader> createState() => _ReaderState();
}

class _ReaderState extends ConsumerState<_Reader> {
  late final Voice _voice = ref.read(voiceProvider);
  var _speaking = false;

  @override
  void dispose() {
    if (_speaking) _voice.stop();
    super.dispose();
  }

  Future<void> _toggle() async {
    if (_speaking) {
      setState(() => _speaking = false);
      return _voice.stop();
    }
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _speaking = true);
    final ok = await _voice.speak(widget.spoken);
    if (!mounted) return;
    setState(() => _speaking = false);
    if (!ok) {
      messenger.showSnackBar(
        const SnackBar(
          content: Text(
            'Suara bahasa Indonesia belum tersedia di HP ini. Pasang lewat '
            'Setelan HP > Text-to-speech.',
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(widget.appBarTitle)),
    body: ListView(
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
      children: [
        ...widget.header,
        const SizedBox(height: 8),
        const Divider(color: AppColors.divider, height: 1),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            BookmarkButton(id: widget.id),
            IconButton(
              tooltip: _speaking ? 'Hentikan suara' : 'Bacakan',
              icon: Icon(_speaking ? Icons.stop : Icons.volume_up_outlined),
              onPressed: _toggle,
            ),
          ],
        ),
        const Divider(color: AppColors.divider, height: 1),
        const SizedBox(height: 16),
        // Teks isi memakai font bacaan.
        DefaultTextStyle.merge(
          style: Theme.of(
            context,
          ).textTheme.bodySmall?.copyWith(fontSize: 14, height: 1.5),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: widget.children,
          ),
        ),
      ],
    ),
  );
}
