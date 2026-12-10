import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/format.dart';
import '../../data/app_store.dart';
import '../../data/mock/mock_data.dart';
import '../../data/models/content.dart';
import '../education/content_screens.dart';
import '../shared/widgets.dart';

Product? productById(String id) =>
    productList.where((p) => p.id == id).firstOrNull;

const shopNotice =
    'Simulasi: tidak ada barang yang dijual atau dikirim. Harga hanya contoh; '
    'merek milik pemiliknya masing-masing.';

/// Tombol keranjang dengan jumlah barang.
class CartButton extends ConsumerWidget {
  const CartButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final count = ref.watch(appStoreProvider.select((s) => s.cartCount));
    return IconButton(
      tooltip: 'Keranjang, $count barang',
      onPressed: () => context.push('/keranjang'),
      icon: Badge(
        isLabelVisible: count > 0,
        label: Text('$count'),
        child: const Icon(Icons.shopping_cart_outlined),
      ),
    );
  }
}

/// Foto produk di latar putih, atau ikon bila belum ada foto.
class ProductImage extends StatelessWidget {
  const ProductImage(this.product, {super.key, required this.size, this.label});
  final Product product;
  final double size;
  final String? label;

  @override
  Widget build(BuildContext context) => switch (product.image) {
    final image? => ContentImage(
      image,
      width: size,
      height: size,
      label: label,
    ),
    null => SizedBox.square(
      dimension: size,
      child: Icon(Icons.inventory_2_outlined, size: size / 2),
    ),
  };
}

class _Price extends StatelessWidget {
  const _Price(this.product);
  final Product product;

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: 8,
    crossAxisAlignment: WrapCrossAlignment.center,
    children: [
      Text(
        formatRupiah(product.price),
        style: TextStyle(
          fontWeight: FontWeight.w600,
          color: Theme.of(context).colorScheme.primary,
        ),
      ),
      Text(
        formatRupiah(product.strikePrice),
        semanticsLabel: 'harga sebelumnya ${formatRupiah(product.strikePrice)}',
        style: Theme.of(
          context,
        ).textTheme.bodySmall?.copyWith(decoration: TextDecoration.lineThrough),
      ),
    ],
  );
}

void _added(BuildContext context, Product p) => ScaffoldMessenger.of(context)
  ..hideCurrentSnackBar()
  ..showSnackBar(
    SnackBar(
      content: Text('${p.name} masuk keranjang.'),
      // Singkat, agar tidak lama menutupi tombol di bawah.
      duration: const Duration(milliseconds: 1500),
    ),
  );

/// Tab Belanja: katalog per kategori dengan pencarian.
class ShopScreen extends ConsumerStatefulWidget {
  const ShopScreen({super.key});

  @override
  ConsumerState<ShopScreen> createState() => _ShopScreenState();
}

class _ShopScreenState extends ConsumerState<ShopScreen> {
  ProductCategory? _category;
  var _query = '';

  @override
  Widget build(BuildContext context) {
    final products = productList
        .where(
          (p) =>
              (_category == null || p.category == _category) &&
              p.name.toLowerCase().contains(_query.trim().toLowerCase()),
        )
        .toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Produk Rekomendasi'),
        actions: [
          IconButton(
            tooltip: 'Pesanan saya',
            icon: const Icon(Icons.receipt_long_outlined),
            onPressed: () => context.push('/pesanan'),
          ),
          const CartButton(),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextField(
            onChanged: (v) => setState(() => _query = v),
            decoration: const InputDecoration(
              hintText: 'Cari produk',
              prefixIcon: Icon(Icons.search),
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: [
              for (final c in [null, ...ProductCategory.values])
                ChoiceChip(
                  label: Text(c?.label ?? 'Semua'),
                  selected: _category == c,
                  onSelected: (_) => setState(() => _category = c),
                ),
            ],
          ),
          const SampleNotice(shopNotice),
          const SizedBox(height: 12),
          if (products.isEmpty)
            const Padding(
              padding: EdgeInsets.all(24),
              child: Text(
                'Produk tidak ditemukan.',
                textAlign: TextAlign.center,
              ),
            ),
          for (final p in products)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Card(
                child: InkWell(
                  borderRadius: BorderRadius.circular(12),
                  onTap: () => context.push('/produk/${p.id}'),
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        ProductImage(p, size: 88),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(p.name),
                              const SizedBox(height: 4),
                              _Price(p),
                              TextButton.icon(
                                onPressed: () {
                                  ref
                                      .read(appStoreProvider.notifier)
                                      .addToCart(p.id);
                                  _added(context, p);
                                },
                                icon: const Icon(Icons.add),
                                label: const Text('Tambah'),
                              ),
                            ],
                          ),
                        ),
                      ],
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

class ProductScreen extends ConsumerWidget {
  const ProductScreen({super.key, required this.id});
  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = productById(id);
    if (p == null) return const NotFoundScreen();
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Detail Produk'),
        actions: const [CartButton()],
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Center(child: ProductImage(p, size: 240, label: 'Foto ${p.name}')),
          const SizedBox(height: 16),
          Text(p.name, style: theme.textTheme.titleLarge),
          const SizedBox(height: 8),
          _Price(p),
          Text('${p.sold} terjual (angka contoh)'),
          const SizedBox(height: 16),
          Text('Deskripsi', style: theme.textTheme.titleMedium),
          Text(p.description),
          Text('Berat: ${p.weightGram} gram'),
          const SizedBox(height: 16),
          Text('Pengiriman', style: theme.textTheme.titleMedium),
          Text('Dikirim dari ${p.originCity}'),
          const SampleNotice(shopNotice),
          const SizedBox(height: 16),
          OutlinedButton.icon(
            onPressed: () {
              ref.read(appStoreProvider.notifier).addToCart(p.id);
              _added(context, p);
            },
            icon: const Icon(Icons.add_shopping_cart),
            label: const Text('Keranjang'),
          ),
          const SizedBox(height: 8),
          FilledButton(
            onPressed: () => context.push('/checkout?beli=${p.id}'),
            child: const Text('Beli Langsung'),
          ),
        ],
      ),
    );
  }
}
