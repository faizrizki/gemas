import '../chat/knowledge.dart';
import '../mock/mock_data.dart';

class BotLink {
  const BotLink(this.label, this.route);
  final String label;
  final String route;
}

class BotReply {
  const BotReply(this.text, {this.links = const [], this.urgent = false});
  final String text;
  final List<BotLink> links;
  final bool urgent;
}

const fallbackText =
    'Maaf, saya belum menemukan jawaban yang pas. Coba tanyakan dengan '
    'kata lain, misalnya seputar MPASI, ASI, imunisasi, diare, atau '
    'posyandu. Untuk keluhan kesehatan, tanyakan langsung ke tenaga '
    'kesehatan.';

/// Contoh pertanyaan yang ditampilkan sebagai saran.
const suggestedQuestions = <String>[
  'Kapan mulai MPASI?',
  'Anak susah makan',
  'Apa itu stunting?',
  'Jadwal imunisasi',
  'Anak demam, harus bagaimana?',
  'Ide menu MPASI',
];

String _normalize(String s) =>
    s.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]+'), ' ').trim();

/// Apakah semua kata pada [trigger] cocok dengan awalan kata pada [words];
/// kata berakhiran `\$` harus persis sama.
bool _matches(String trigger, List<String> words) {
  for (final raw in trigger.split(RegExp(r'\s+'))) {
    final exact = raw.endsWith('\$');
    final t = _normalize(raw);
    if (t.isEmpty) continue;
    final ok = exact ? words.contains(t) : words.any((w) => w.startsWith(t));
    if (!ok) return false;
  }
  return true;
}

int _tokenCount(String trigger) =>
    trigger.split(RegExp(r'\s+')).where((e) => e.isNotEmpty).length;

/// Menjawab [question] dari materi lokal. [ageMonths] (opsional) adalah usia
/// anak pertama untuk menyesuaikan jawaban.
BotReply answerQuestion(String question, {int? ageMonths}) {
  final words = _normalize(
    question,
  ).split(' ').where((e) => e.isNotEmpty).toList();
  if (words.isEmpty) return const BotReply(fallbackText);

  final urgent = redFlagTriggers.any((t) => _matches(t, words));

  KnowledgeEntry? best;
  var bestScore = 0;
  for (final e in knowledge) {
    var score = 0;
    for (final t in e.triggers) {
      if (_matches(t, words)) score += 1 + _tokenCount(t);
    }
    if (score > bestScore) {
      best = e;
      bestScore = score;
    }
  }

  if (best != null && bestScore >= 2) {
    final note = best.ageNote;
    final extra = note != null && ageMonths != null && ageMonths < 3
        ? '\n\n$note'
        : '';
    final isUrgent = urgent || best.urgent;
    final body = best.id == 'resep'
        ? _recipeAnswer(best, ageMonths)
        : BotReply(best.answer, links: _links(best.links));
    return BotReply(
      isUrgent && !best.urgent
          ? '$emergencyPrefix\n\n${body.text}$extra'
          : '${body.text}$extra',
      links: _withDangerLink(body.links, isUrgent),
      urgent: isUrgent,
    );
  }

  if (urgent) {
    return BotReply(
      emergencyPrefix,
      links: _withDangerLink(const [], true),
      urgent: true,
    );
  }

  final found = _searchContent(words);
  if (found.isNotEmpty) {
    return BotReply(
      'Saya menemukan materi yang mungkin sesuai di aplikasi:',
      links: found,
    );
  }
  return const BotReply(fallbackText);
}

List<BotLink> _links(List<(String, String)> l) => [
  for (final (label, route) in l) BotLink(label, route),
];

List<BotLink> _withDangerLink(List<BotLink> links, bool urgent) {
  if (!urgent || links.any((l) => l.route == '/artikel/a20')) return links;
  return [...links, const BotLink('Artikel tanda bahaya', '/artikel/a20')];
}

BotReply _recipeAnswer(KnowledgeEntry e, int? ageMonths) {
  final fit = [
    for (final r in recipeList)
      if (ageMonths == null || r.minAgeMonths <= ageMonths) r,
  ];
  if (fit.isEmpty) {
    return BotReply(
      'Belum ada resep untuk usia ini di aplikasi. Bayi di bawah 6 bulan '
      'cukup ASI saja.',
      links: const [BotLink('Semua materi', '/edukasi')],
    );
  }
  // Tampilkan yang paling cocok dengan usia (minimal usia terbesar dulu).
  fit.sort((a, b) => b.minAgeMonths.compareTo(a.minAgeMonths));
  final top = fit.take(3).toList();
  final intro = ageMonths == null
      ? e.answer
      : 'Ide menu MPASI untuk usia $ageMonths bulan, tanpa gula dan garam '
            'tambahan. Sesuaikan tekstur dengan usia anak.';
  return BotReply(
    intro,
    links: [for (final r in top) BotLink(r.title, '/resep/${r.id}')],
  );
}

/// Mencari artikel dan resep yang judul atau isinya memuat kata pada
/// pertanyaan. Mengembalikan paling banyak 3 tautan.
List<BotLink> _searchContent(List<String> words) {
  final keys = words
      .where((w) => w.length >= 4 && !_stopWords.contains(w))
      .toList();
  if (keys.isEmpty) return const [];
  final scored = <(int, BotLink)>[];
  for (final a in articleList) {
    final title = _normalize(a.title);
    final body = _normalize(a.body.join(' '));
    var s = 0;
    for (final k in keys) {
      if (title.contains(k)) s += 3;
      if (body.contains(k)) s += 1;
    }
    if (s > 0) scored.add((s, BotLink(a.title, '/artikel/${a.id}')));
  }
  for (final r in recipeList) {
    final title = _normalize(r.title);
    final body = _normalize('${r.summary} ${r.ingredients.join(' ')}');
    var s = 0;
    for (final k in keys) {
      if (title.contains(k)) s += 3;
      if (body.contains(k)) s += 1;
    }
    if (s > 0) scored.add((s, BotLink(r.title, '/resep/${r.id}')));
  }
  scored.sort((a, b) => b.$1.compareTo(a.$1));
  return [for (final (_, l) in scored.take(3)) l];
}

const _stopWords = {
  'yang',
  'dengan',
  'untuk',
  'dari',
  'pada',
  'adalah',
  'apakah',
  'bagaimana',
  'kenapa',
  'mengapa',
  'bisa',
  'tidak',
  'saya',
  'anak',
  'bunda',
  'agar',
  'atau',
  'dan',
  'itu',
  'ini',
  'cara',
  'apa',
  'kapan',
  'berapa',
};
