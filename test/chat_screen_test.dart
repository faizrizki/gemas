import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'app_test.dart' show oneChild, pumpApp;
import 'growth_test.dart' show go;

void main() {
  setUpAll(() => initializeDateFormatting('id_ID'));

  testWidgets('ChatBot menjawab pertanyaan dan menautkan artikel', (
    tester,
  ) async {
    await pumpApp(tester, oneChild);
    await go(tester, '/chatbot');
    expect(find.textContaining('Halo Bunda, Saya Asisten Gemas'), findsOne);

    await tester.enterText(find.byType(TextField), 'Kapan mulai MPASI?');
    await tester.tap(find.byTooltip('Kirim'));
    await tester.pumpAndSettle();
    expect(find.textContaining('tanda siap'), findsOne);

    await tester.tap(find.widgetWithText(ActionChip, 'Artikel kapan mulai MPASI'));
    await tester.pumpAndSettle();
    expect(find.textContaining('MPASI'), findsWidgets);
  });

  testWidgets('tanda bahaya ditandai Perhatian', (tester) async {
    await pumpApp(tester, oneChild);
    await go(tester, '/chatbot');
    await tester.enterText(find.byType(TextField), 'anak kejang');
    await tester.tap(find.byTooltip('Kirim'));
    await tester.pumpAndSettle();
    expect(find.text('Perhatian'), findsOne);
    expect(find.textContaining('112'), findsWidgets);
  });
}
