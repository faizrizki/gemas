import 'package:flutter_test/flutter_test.dart';
import 'package:gemas/data/chat/knowledge.dart';
import 'package:gemas/data/logic/chatbot.dart';
import 'package:gemas/data/mock/mock_data.dart';

void main() {
  String text(String q, {int? age}) => answerQuestion(q, ageMonths: age).text;

  test('pertanyaan umum dijawab dari materi yang tepat', () {
    expect(text('Kapan mulai MPASI?'), contains('6 bulan'));
    expect(text('anak saya susah makan'), contains('menolak makan'));
    expect(text('apa itu stunting'), contains('terlalu pendek'));
    expect(text('jadwal imunisasi'), contains('Imunisasi'));
    expect(text('cara cuci tangan yang benar'), contains('sabun'));
    expect(text('Posyandu terdekat dimana'), contains('Posyandu'));
  });

  test('kata "artikel" tidak dianggap pemicu AR', () {
    expect(text('ada artikel apa saja'), isNot(contains('AR Pengukuran')));
    expect(text('fitur AR'), contains('belum tersedia'));
  });

  test('tanda bahaya diberi anjuran segera ke fasilitas kesehatan', () {
    for (final q in [
      'anak saya kejang',
      'bayi sesak napas',
      'anak muntah darah',
      'bab ada darah',
    ]) {
      final r = answerQuestion(q);
      expect(r.urgent, isTrue, reason: q);
      expect(r.text, contains('112'), reason: q);
      expect(r.links.any((l) => l.route == '/artikel/a20'), isTrue);
    }
  });

  test('kurang darah bukan keadaan darurat', () {
    expect(answerQuestion('anak kurang darah').urgent, isFalse);
  });

  test('demam pada bayi kecil mendapat catatan tambahan', () {
    expect(text('anak demam', age: 2), contains('di bawah 3 bulan'));
    expect(text('anak demam', age: 10), isNot(contains('di bawah 3 bulan')));
  });

  test('tidak memberi dosis obat', () {
    expect(text('berapa dosis paracetamol'), contains('tidak bisa memberi'));
  });

  test('ide menu menyesuaikan usia anak', () {
    final r = answerQuestion('ide menu mpasi', ageMonths: 7);
    expect(r.links, isNotEmpty);
    for (final l in r.links) {
      final id = l.route.split('/').last;
      final recipe = recipeList.firstWhere((e) => e.id == id);
      expect(recipe.minAgeMonths, lessThanOrEqualTo(7));
    }
    expect(text('ide menu mpasi', age: 3), contains('ASI saja'));
  });

  test('pertanyaan tak dikenal menghasilkan cadangan, bukan error', () {
    expect(answerQuestion('').text, fallbackText);
    expect(answerQuestion('xyzzy qwerty').text, fallbackText);
  });

  test('pencarian isi artikel dipakai bila tidak ada entri yang cocok', () {
    final r = answerQuestion('kandungan alpukat');
    expect(r.links, isNotEmpty);
  });

  test('semua saran pertanyaan dijawab', () {
    for (final q in suggestedQuestions) {
      expect(answerQuestion(q).text, isNot(fallbackText), reason: q);
    }
  });

  group('integritas materi', () {
    test('id artikel dan resep unik', () {
      final ids = [
        ...articleList.map((e) => e.id),
        ...recipeList.map((e) => e.id),
      ];
      expect(ids.toSet().length, ids.length);
    });

    test('semua tautan di materi chatbot menuju konten yang ada', () {
      final aIds = articleList.map((e) => e.id).toSet();
      final rIds = recipeList.map((e) => e.id).toSet();
      const fixed = {'/posyandu', '/edukasi', '/pengaturan'};
      for (final e in knowledge) {
        for (final (_, route) in e.links) {
          if (fixed.contains(route)) continue;
          final parts = route.split('/');
          final ok = switch (parts[1]) {
            'artikel' => aIds.contains(parts[2]),
            'resep' => rIds.contains(parts[2]),
            _ => false,
          };
          expect(ok, isTrue, reason: '${e.id}: $route');
        }
      }
    });

    test('id entri unik dan punya pemicu', () {
      expect(knowledge.map((e) => e.id).toSet().length, knowledge.length);
      for (final e in knowledge) {
        expect(e.triggers, isNotEmpty, reason: e.id);
      }
    });

    test('artikel punya isi dan tidak memuat dosis', () {
      final dose = RegExp(r'\d+\s?(mg|mcg|iu|ml/kg)\b', caseSensitive: false);
      for (final a in articleList) {
        expect(a.body, isNotEmpty, reason: a.id);
        expect(dose.hasMatch(a.body.join(' ')), isFalse, reason: a.id);
      }
      for (final e in knowledge) {
        expect(dose.hasMatch(e.answer), isFalse, reason: e.id);
      }
    });
  });
}
