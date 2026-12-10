import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/format.dart';
import '../../core/theme/app_colors.dart';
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
  const CartButton({super.key, this.color});
  final Color? color;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final count = ref.watch(appStoreProvider.select((s) => s.cartCount));
    return IconButton(
      tooltip: 'Keranjang, $count barang',
      color: color,
      onPressed: () => context.push('/keranjang'),
      icon: Badge(
        isLabelVisible: count > 0,
        label: Text('$count'),
        child: const Icon(Icons.shopping_bag_outlined),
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
  const _Price(this.product, {this.size = 14});
  final Product product;
  final double size;

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: 8,
    crossAxisAlignment: WrapCrossAlignment.center,
    children: [
      Text(
        formatRupiah(product.price),
        style: TextStyle(
          fontSize: size,
          fontWeight: FontWeight.w700,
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
  // Disimpan di sini agar teks tidak hilang saat kotak cari tergulung jauh.
  final _search = TextEditingController();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final products = productList
        .where(
          (p) =>
              (_category == null || p.category == _category) &&
              p.name.toLowerCase().contains(_search.text.trim().toLowerCase()),
        )
        .toList();
    final theme = Theme.of(context);
    final dark = theme.brightness == Brightness.dark;

    Widget card(Product p) => Card(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
        side: BorderSide(color: dark ? Colors.white12 : AppColors.divider),
      ),
      elevation: 0,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => context.push('/produk/${p.id}'),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AspectRatio(
              aspectRatio: 1,
              child: switch (p.image) {
                final image? => ContentImage(image, radius: 0),
                null => const Icon(Icons.inventory_2_outlined, size: 56),
              },
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      p.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodyMedium?.copyWith(fontSize: 13),
                    ),
                    const SizedBox(height: 4),
                    _Price(p),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(10, 0, 10, 8),
              child: SmallButton(
                '+Tambah',
                outlined: true,
                onPressed: () {
                  ref.read(appStoreProvider.notifier).addToCart(p.id);
                  _added(context, p);
                },
              ),
            ),
          ],
        ),
      ),
    );

    return Scaffold(
      appBar: blueAppBar(
        'Produk Rekomendasi',
        actions: [
          IconButton(
            tooltip: 'Pesanan saya',
            icon: const Icon(Icons.receipt_long_outlined),
            onPressed: () => context.push('/pesanan'),
          ),
          const CartButton(color: Colors.white),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 16),
        children: [
          BlueHeader(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 12, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Penuhi Kebutuhan Bunda dan Buah Hati dengan Lebih Mudah '
                    'dan Praktis!',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: Colors.white,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Padding(
                    padding: const EdgeInsets.only(right: 12),
                    child: TextField(
                      controller: _search,
                      onChanged: (_) => setState(() {}),
                      decoration: InputDecoration(
                        hintText: 'Cari di sini...',
                        prefixIcon: const Icon(Icons.search),
                        isDense: true,
                        fillColor: dark ? AppColors.darkSurface : Colors.white,
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Row(
              children: [
                for (final c in [null, ...ProductCategory.values])
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(c?.label ?? 'Semua'),
                      selected: _category == c,
                      showCheckmark: false,
                      side: BorderSide.none,
                      backgroundColor: dark
                          ? Colors.white10
                          : const Color(0xFFE6E6E6),
                      selectedColor: dark
                          ? theme.colorScheme.primaryContainer
                          : const Color(0xFFB3D1F8),
                      onSelected: (_) => setState(() => _category = c),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          if (products.isEmpty)
            const Padding(
              padding: EdgeInsets.all(24),
              child: Text(
                'Produk tidak ditemukan.',
                textAlign: TextAlign.center,
              ),
            ),
          // Baris berisi dua kartu; tingginya mengikuti isi agar font besar muat.
          for (var i = 0; i < products.length; i += 2)
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 8),
              child: IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(child: card(products[i])),
                    const SizedBox(width: 8),
                    Expanded(
                      child: i + 1 < products.length
                          ? card(products[i + 1])
                          : const SizedBox(),
                    ),
                  ],
                ),
              ),
            ),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 24),
            child: SampleNotice(shopNotice),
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
    final dark = theme.brightness == Brightness.dark;
    final heading = theme.textTheme.titleSmall?.copyWith(
      fontWeight: FontWeight.w700,
    );
    final gap = Container(
      height: 8,
      color: dark ? Colors.white10 : const Color(0xFFE6E6E6),
    );
    Widget block(List<Widget> children) => Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: children,
      ),
    );

    return Scaffold(
      appBar: AppBar(actions: const [CartButton()]),
      bottomNavigationBar: Material(
        elevation: 8,
        color: theme.colorScheme.surface,
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
            child: Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () {
                      ref.read(appStoreProvider.notifier).addToCart(p.id);
                      _added(context, p);
                    },
                    child: const Text('+ Keranjang'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: FilledButton(
                    onPressed: () => context.push('/checkout?beli=${p.id}'),
                    child: const Text('Beli Langsung'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      body: ListView(
        children: [
          ColoredBox(
            color: Colors.white,
            child: Center(
              child: ProductImage(p, size: 340, label: 'Foto ${p.name}'),
            ),
          ),
          block([
            _Price(p, size: 20),
            const SizedBox(height: 4),
            Text(p.name),
            const SizedBox(height: 4),
            Text(
              'Terjual ${p.sold} (angka contoh)',
              style: theme.textTheme.bodySmall,
            ),
          ]),
          gap,
          block([
            Text('Deskripsi Produk', style: heading),
            const SizedBox(height: 4),
            Text(p.description),
            Text('Berat : ${p.weightGram} gram'),
          ]),
          gap,
          block([
            Text('Pengiriman', style: heading),
            const SizedBox(height: 4),
            Row(
              children: [
                const Icon(Icons.location_on_outlined, size: 16),
                const SizedBox(width: 4),
                Expanded(child: Text('Dikirim dari ${p.originCity}')),
              ],
            ),
            const SampleNotice(shopNotice),
          ]),
        ],
      ),
    );
  }
}
