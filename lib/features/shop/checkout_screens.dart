import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/format.dart';
import '../../data/app_store.dart';
import '../../data/models/content.dart';
import '../shared/widgets.dart';
import 'shop_screen.dart';

const shippingCost = 10000;

enum PaymentMethod {
  transfer('Transfer bank'),
  ewallet('E-wallet'),
  cod('Bayar di tempat');

  const PaymentMethod(this.label);
  final String label;
}

int _subtotal(Map<String, int> items) => items.entries.fold(
  0,
  (sum, e) => sum + (productById(e.key)?.price ?? 0) * e.value,
);

Widget _amount(String label, int value, {bool bold = false}) {
  final style = bold ? const TextStyle(fontWeight: FontWeight.w600) : null;
  return Padding(
    padding: const EdgeInsets.symmetric(vertical: 2),
    child: Row(
      children: [
        Expanded(child: Text(label, style: style)),
        Text(formatRupiah(value), style: style),
      ],
    ),
  );
}

class CartScreen extends ConsumerWidget {
  const CartScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cart = ref.watch(appStoreProvider.select((s) => s.cart));
    final store = ref.read(appStoreProvider.notifier);

    return Scaffold(
      appBar: AppBar(title: const Text('Keranjang')),
      body: cart.isEmpty
          ? const Center(child: Text('Keranjang masih kosong.'))
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                for (final MapEntry(key: id, value: qty) in cart.entries)
                  if (productById(id) case final p?)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Card(
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  ProductImage(p, size: 56),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(p.name),
                                        Text(formatRupiah(p.price * qty)),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                              Row(
                                children: [
                                  IconButton(
                                    tooltip: 'Kurangi ${p.name}',
                                    icon: const Icon(Icons.remove),
                                    onPressed: () =>
                                        store.setCartQty(id, qty - 1),
                                  ),
                                  Text('$qty'),
                                  IconButton(
                                    tooltip: 'Tambah ${p.name}',
                                    icon: const Icon(Icons.add),
                                    onPressed: () =>
                                        store.setCartQty(id, qty + 1),
                                  ),
                                  const Spacer(),
                                  IconButton(
                                    tooltip: 'Hapus ${p.name}',
                                    icon: const Icon(Icons.delete_outline),
                                    onPressed: () => store.setCartQty(id, 0),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                const SizedBox(height: 8),
                _amount('Subtotal', _subtotal(cart), bold: true),
                const SizedBox(height: 12),
                FilledButton(
                  onPressed: () => context.push('/checkout'),
                  child: const Text('Checkout'),
                ),
              ],
            ),
    );
  }
}

/// [buyNowId] untuk "Beli Langsung"; null berarti isi keranjang.
class CheckoutScreen extends ConsumerStatefulWidget {
  const CheckoutScreen({super.key, this.buyNowId});
  final String? buyNowId;

  @override
  ConsumerState<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends ConsumerState<CheckoutScreen> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _address = TextEditingController();
  var _payment = PaymentMethod.transfer;
  var _saving = false;

  @override
  void dispose() {
    _name.dispose();
    _address.dispose();
    super.dispose();
  }

  Future<void> _order(Map<String, int> items) async {
    if (_saving || !_form.currentState!.validate()) return;
    setState(() => _saving = true);
    final now = DateTime.now();
    final router = GoRouter.of(context);
    await ref
        .read(appStoreProvider.notifier)
        .placeOrder(
          Order(
            id: now.microsecondsSinceEpoch.toString(),
            date: now,
            address: '${_name.text.trim()}\n${_address.text.trim()}',
            items: items,
            shipping: shippingCost,
            status: _payment == PaymentMethod.cod
                ? OrderStatus.dikemas
                : OrderStatus.menungguBayar,
          ),
          fromCart: widget.buyNowId == null,
        );
    router.go('/belanja');
    router.push('/pesanan');
  }

  String? _required(String? t) =>
      (t ?? '').trim().isEmpty ? 'Wajib diisi' : null;

  @override
  Widget build(BuildContext context) {
    final cart = ref.watch(appStoreProvider.select((s) => s.cart));
    final buy = widget.buyNowId;
    final items = buy == null ? cart : {if (productById(buy) != null) buy: 1};
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Checkout')),
      body: items.isEmpty
          ? const Center(child: Text('Tidak ada barang untuk dibayar.'))
          : Form(
              key: _form,
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const SampleNotice(
                      'Simulasi. Tidak ada uang yang ditarik dan tidak ada '
                      'barang yang dikirim. Boleh isi nama dan alamat karangan.',
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Alamat Pengiriman',
                      style: theme.textTheme.titleMedium,
                    ),
                    const SizedBox(height: 8),
                    TextFormField(
                      controller: _name,
                      validator: _required,
                      textCapitalization: TextCapitalization.words,
                      decoration: const InputDecoration(
                        labelText: 'Nama penerima',
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _address,
                      validator: _required,
                      minLines: 2,
                      maxLines: 4,
                      decoration: const InputDecoration(labelText: 'Alamat'),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Metode Pembayaran',
                      style: theme.textTheme.titleMedium,
                    ),
                    for (final m in PaymentMethod.values)
                      RadioListTile<PaymentMethod>(
                        value: m,
                        groupValue: _payment,
                        onChanged: (v) => setState(() => _payment = v!),
                        title: Text('${m.label} (simulasi)'),
                        contentPadding: EdgeInsets.zero,
                      ),
                    const SizedBox(height: 8),
                    Text('Ringkasan', style: theme.textTheme.titleMedium),
                    for (final MapEntry(key: id, value: qty) in items.entries)
                      if (productById(id) case final p?)
                        _amount('$qty × ${p.name}', p.price * qty),
                    _amount('Ongkos kirim', shippingCost),
                    const Divider(),
                    _amount(
                      'Total',
                      _subtotal(items) + shippingCost,
                      bold: true,
                    ),
                    const SizedBox(height: 16),
                    FilledButton(
                      onPressed: _saving ? null : () => _order(items),
                      child: const Text('Buat Pesanan (Simulasi)'),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}

const _nextAction = {
  OrderStatus.menungguBayar: 'Simulasikan pembayaran',
  OrderStatus.dikemas: 'Simulasikan pengiriman',
  OrderStatus.dikirim: 'Pesanan diterima',
};

class OrdersScreen extends ConsumerWidget {
  const OrdersScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final orders = ref.watch(appStoreProvider.select((s) => s.orders));
    return Scaffold(
      appBar: AppBar(title: const Text('Pesanan Saya')),
      body: orders.isEmpty
          ? const Center(child: Text('Belum ada pesanan.'))
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                const SampleNotice(shopNotice),
                const SizedBox(height: 12),
                for (final o in orders)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Card(
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              o.status.label,
                              style: TextStyle(
                                fontWeight: FontWeight.w600,
                                color: o.status == OrderStatus.diterima
                                    ? okColor(context)
                                    : Theme.of(context).colorScheme.primary,
                              ),
                            ),
                            Text(formatDate(o.date)),
                            for (final MapEntry(key: id, value: qty)
                                in o.items.entries)
                              Text(
                                '$qty × ${productById(id)?.name ?? 'Produk'}',
                              ),
                            Text(
                              'Total ${formatRupiah(_subtotal(o.items) + o.shipping)}',
                            ),
                            Text(o.address),
                            if (_nextAction[o.status] case final label?)
                              Align(
                                alignment: Alignment.centerRight,
                                child: TextButton(
                                  onPressed: () => ref
                                      .read(appStoreProvider.notifier)
                                      .advanceOrder(o.id),
                                  child: Text(label),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
              ],
            ),
    );
  }
}
