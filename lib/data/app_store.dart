import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'logic/backup.dart';
import 'models/child.dart';
import 'models/content.dart';

/// Diisi di `main` (dan di tes) lewat override.
final prefsProvider = Provider<SharedPreferences>(
  (ref) => throw UnimplementedError('prefsProvider belum di-override'),
);

class AppState {
  const AppState({
    this.children = const [],
    this.onboarded = false,
    this.darkMode = false,
    this.largeFont = false,
    this.reminders = false,
    this.bookmarks = const {},
    this.cart = const {},
    this.orders = const [],
  });

  final List<Child> children;
  final bool onboarded, darkMode, largeFont, reminders;

  /// id artikel, resep, atau video yang disimpan.
  final Set<String> bookmarks;

  /// Keranjang simulasi: id produk -> jumlah.
  final Map<String, int> cart;

  /// Pesanan simulasi, terbaru di depan.
  final List<Order> orders;

  int get cartCount => cart.values.fold(0, (a, b) => a + b);

  AppState copyWith({
    List<Child>? children,
    bool? onboarded,
    bool? darkMode,
    bool? largeFont,
    bool? reminders,
    Set<String>? bookmarks,
    Map<String, int>? cart,
    List<Order>? orders,
  }) => AppState(
    children: children ?? this.children,
    onboarded: onboarded ?? this.onboarded,
    darkMode: darkMode ?? this.darkMode,
    largeFont: largeFont ?? this.largeFont,
    reminders: reminders ?? this.reminders,
    bookmarks: bookmarks ?? this.bookmarks,
    cart: cart ?? this.cart,
    orders: orders ?? this.orders,
  );

  Child? childById(String id) {
    for (final c in children) {
      if (c.id == id) return c;
    }
    return null;
  }
}

/// Data disimpan di HP. Sinkronisasi Supabase menyusul.
class AppStore extends Notifier<AppState> {
  static const _children = 'children';
  static const _onboarded = 'onboarded';
  static const _dark = 'darkMode';
  static const _large = 'largeFont';
  static const _reminders = 'reminders';
  static const _bookmarks = 'bookmarks';
  static const _cart = 'cart';
  static const _orders = 'orders';

  SharedPreferences get _prefs => ref.read(prefsProvider);

  @override
  AppState build() {
    final p = _prefs;
    final raw = p.getString(_children);
    return AppState(
      children: raw == null
          ? const []
          : (jsonDecode(raw) as List)
                .map((e) => Child.fromJson(e as Map<String, dynamic>))
                .toList(),
      onboarded: p.getBool(_onboarded) ?? false,
      darkMode: p.getBool(_dark) ?? false,
      largeFont: p.getBool(_large) ?? false,
      reminders: p.getBool(_reminders) ?? false,
      bookmarks: {...?p.getStringList(_bookmarks)},
      cart: Map<String, int>.from(
        jsonDecode(p.getString(_cart) ?? '{}') as Map,
      ),
      orders: [
        for (final o in jsonDecode(p.getString(_orders) ?? '[]') as List)
          Order.fromJson(o as Map<String, dynamic>),
      ],
    );
  }

  Future<void> _saveChildren(List<Child> list) async {
    state = state.copyWith(children: list);
    await _prefs.setString(
      _children,
      jsonEncode(list.map((c) => c.toJson()).toList()),
    );
  }

  /// Tambah anak baru, atau ganti anak dengan id yang sama.
  Future<void> saveChild(Child child) {
    final exists = state.childById(child.id) != null;
    return _saveChildren([
      for (final c in state.children) c.id == child.id ? child : c,
      if (!exists) child,
    ]);
  }

  Future<void> deleteChild(String id) =>
      _saveChildren(state.children.where((c) => c.id != id).toList());

  /// Tambah pengukuran, atau ganti yang id-nya sama.
  Future<void> saveMeasurement(String childId, Measurement m) {
    final child = state.childById(childId);
    if (child == null) return Future.value();
    final exists = child.measurements.any((e) => e.id == m.id);
    return saveChild(
      child.copyWith(
        measurements: [
          for (final e in child.measurements) e.id == m.id ? m : e,
          if (!exists) m,
        ],
      ),
    );
  }

  Future<void> deleteMeasurement(String childId, String measurementId) {
    final child = state.childById(childId);
    if (child == null) return Future.value();
    return saveChild(
      child.copyWith(
        measurements: [
          for (final e in child.measurements)
            if (e.id != measurementId) e,
        ],
      ),
    );
  }

  /// Tandai dosis sudah diberikan ([doses]: id -> tanggal atau null).
  Future<void> confirmVaccines(String childId, Map<String, DateTime?> doses) {
    final child = state.childById(childId);
    if (child == null) return Future.value();
    return saveChild(
      child.copyWith(vaccinations: {...child.vaccinations, ...doses}),
    );
  }

  Future<void> unconfirmVaccine(String childId, String vaccineId) {
    final child = state.childById(childId);
    if (child == null) return Future.value();
    return saveChild(
      child.copyWith(vaccinations: {...child.vaccinations}..remove(vaccineId)),
    );
  }

  Future<void> finishOnboarding() async {
    state = state.copyWith(onboarded: true);
    await _prefs.setBool(_onboarded, true);
  }

  Future<void> setDarkMode(bool value) async {
    state = state.copyWith(darkMode: value);
    await _prefs.setBool(_dark, value);
  }

  Future<void> setLargeFont(bool value) async {
    state = state.copyWith(largeFont: value);
    await _prefs.setBool(_large, value);
  }

  Future<void> setReminders(bool value) async {
    state = state.copyWith(reminders: value);
    await _prefs.setBool(_reminders, value);
  }

  Future<void> toggleBookmark(String id) async {
    final next = {...state.bookmarks};
    if (!next.remove(id)) next.add(id);
    state = state.copyWith(bookmarks: next);
    await _prefs.setStringList(_bookmarks, next.toList());
  }

  /// Gabungkan isi cadangan: anak dengan id sama diganti, lainnya tetap.
  Future<void> restore(Backup backup) async {
    final byId = {
      for (final c in state.children) c.id: c,
      for (final c in backup.children) c.id: c,
    };
    final marks = {...state.bookmarks, ...backup.bookmarks};
    state = state.copyWith(bookmarks: marks);
    await _prefs.setStringList(_bookmarks, marks.toList());
    await _saveChildren(byId.values.toList());
    // Dipulihkan sebelum selesai onboarding pun langsung dianggap selesai.
    await finishOnboarding();
  }

  static const maxQty = 99;

  /// Ubah jumlah di keranjang; 0 atau kurang berarti dihapus.
  Future<void> setCartQty(String productId, int qty) async {
    final cart = {...state.cart};
    if (qty <= 0) {
      cart.remove(productId);
    } else {
      cart[productId] = qty > maxQty ? maxQty : qty;
    }
    state = state.copyWith(cart: cart);
    await _prefs.setString(_cart, jsonEncode(cart));
  }

  Future<void> addToCart(String productId) =>
      setCartQty(productId, (state.cart[productId] ?? 0) + 1);

  Future<void> _saveOrders(List<Order> orders) async {
    state = state.copyWith(orders: orders);
    await _prefs.setString(
      _orders,
      jsonEncode([for (final o in orders) o.toJson()]),
    );
  }

  /// Simpan pesanan; [fromCart] mengosongkan keranjang.
  Future<void> placeOrder(Order order, {required bool fromCart}) async {
    await _saveOrders([order, ...state.orders]);
    if (!fromCart) return;
    state = state.copyWith(cart: const {});
    await _prefs.remove(_cart);
  }

  /// Simulasi: majukan pesanan ke status berikutnya.
  Future<void> advanceOrder(String orderId) => _saveOrders([
    for (final o in state.orders)
      o.id == orderId && o.status != OrderStatus.diterima
          ? o.withStatus(OrderStatus.values[o.status.index + 1])
          : o,
  ]);

  Future<void> clearAll() async {
    await _prefs.clear();
    state = const AppState();
  }
}

final appStoreProvider = NotifierProvider<AppStore, AppState>(AppStore.new);
