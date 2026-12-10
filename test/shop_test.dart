import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gemas/data/models/content.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'app_test.dart' show oneChild, pumpApp, smallPhone;
import 'growth_test.dart' show go, tapVisible;

Future<void> openShop(WidgetTester tester) async {
  await tester.tap(find.text('Belanja').last);
  await tester.pumpAndSettle();
}

void main() {
  setUpAll(() => initializeDateFormatting('id_ID'));

  testWidgets('keranjang sampai pesanan diterima', (tester) async {
    smallPhone(tester);
    final prefs = await pumpApp(tester, oneChild);
    await openShop(tester);
    await tester.enterText(find.byType(TextField), 'bantal');
    await tester.pumpAndSettle();
    await tapVisible(tester, find.text('+Tambah'));
    expect(jsonDecode(prefs.getString('cart')!), {'pr3': 1});
    // Tunggu pemberitahuan "masuk keranjang" hilang.
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Keranjang, 1 barang'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Tambah Pelukan Bantal Menyusui'));
    await tester.pumpAndSettle();
    expect(find.text('Rp178.000'), findsWidgets);
    await tapVisible(tester, find.text('Checkout'));

    // Alamat kosong ditolak.
    await tester.ensureVisible(find.text('Buat Pesanan (Simulasi)'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Buat Pesanan (Simulasi)'));
    await tester.pumpAndSettle();
    expect(find.text('Wajib diisi'), findsNWidgets(2));

    for (final (label, value) in [
      ('Nama penerima', 'Sari'),
      ('Alamat', 'Jl. Contoh 1'),
    ]) {
      final field = find.widgetWithText(TextFormField, label);
      await tester.ensureVisible(field);
      await tester.pumpAndSettle();
      await tester.enterText(field, value);
    }
    await tester.ensureVisible(find.text('Buat Pesanan (Simulasi)'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Buat Pesanan (Simulasi)'));
    await tester.pumpAndSettle();

    expect(find.text('Menunggu bayar'), findsOneWidget);
    expect(prefs.getString('cart'), isNull);
    for (final action in [
      'Simulasikan pembayaran',
      'Simulasikan pengiriman',
      'Pesanan diterima',
    ]) {
      await tapVisible(tester, find.text(action));
    }
    expect(find.text('Diterima'), findsOneWidget);
    final order = Order.fromJson(
      (jsonDecode(prefs.getString('orders')!) as List).single
          as Map<String, dynamic>,
    );
    expect(order.status, OrderStatus.diterima);
    expect(order.items, {'pr3': 2});
  });

  testWidgets('kata pencarian tetap ada setelah digulir jauh', (tester) async {
    smallPhone(tester);
    await pumpApp(tester, oneChild);
    await openShop(tester);
    await tester.enterText(find.byType(TextField), 'a');
    await tester.pumpAndSettle();
    final list = find.byType(ListView).hitTestable().first;
    await tester.drag(list, const Offset(0, -1500));
    await tester.pumpAndSettle();
    await tester.drag(list, const Offset(0, 3000));
    await tester.pumpAndSettle();
    expect(
      tester.widget<EditableText>(find.byType(EditableText)).controller.text,
      'a',
    );
  });

  testWidgets('beli langsung tidak mengubah keranjang', (tester) async {
    final prefs = await pumpApp(tester, {...oneChild, 'cart': '{"pr1":3}'});
    await go(tester, '/checkout?beli=pr6');
    expect(find.textContaining('1 × Promina'), findsOneWidget);
    for (final (label, value) in [('Nama penerima', 'A'), ('Alamat', 'B')]) {
      await tester.enterText(find.widgetWithText(TextFormField, label), value);
    }
    await tapVisible(tester, find.text('Bayar di tempat (simulasi)'));
    await tester.ensureVisible(find.text('Buat Pesanan (Simulasi)'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Buat Pesanan (Simulasi)'));
    await tester.pumpAndSettle();
    expect(find.text('Dikemas'), findsOneWidget);
    expect(jsonDecode(prefs.getString('cart')!), {'pr1': 3});
  });

  testWidgets('belanja tidak overflow dengan font besar', (tester) async {
    smallPhone(tester);
    tester.platformDispatcher.textScaleFactorTestValue = 1.3;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await pumpApp(tester, {
      ...oneChild,
      'largeFont': true,
      'cart': '{"pr1":99,"pr5":2}',
    });
    Future<void> scroll(Finder finder) async {
      for (var i = 0; i < 6; i++) {
        await tester.drag(finder.first, const Offset(0, -500));
        await tester.pumpAndSettle();
      }
    }

    await openShop(tester);
    await scroll(find.byType(ListView).hitTestable());
    for (final path in ['/produk/pr5', '/keranjang']) {
      await go(tester, path);
      await scroll(find.byType(ListView).hitTestable());
    }
    await go(tester, '/checkout');
    await scroll(find.byType(SingleChildScrollView).hitTestable());
  });
}
