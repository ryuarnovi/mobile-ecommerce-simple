import 'package:flutter/material.dart';
import '../services/cart_service.dart';
import '../services/api.dart';

class ProductDetailScreen extends StatefulWidget {
  final dynamic product;

  const ProductDetailScreen({super.key, required this.product});

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  String get baseUrl => '${ApiService.baseUrl}/';

  String safe(dynamic val, [String def = '']) {
    if (val == null) return def;
    return val.toString();
  }

  Map<String, dynamic> safeMap(dynamic data) {
    if (data == null || data is! Map) return {};
    return Map<String, dynamic>.from(data);
  }

  String fixImageUrl(String url) {
    if (url.isEmpty) return '';
    if (url.startsWith('http')) return url;
    return baseUrl + url;
  }

  Widget buildImage(String url) {
    final imageUrl = fixImageUrl(url);

    if (imageUrl.isEmpty) {
      return _placeholder(Icons.image_not_supported);
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: Image.network(
        imageUrl,
        height: 270,
        width: double.infinity,
        fit: BoxFit.cover,
        loadingBuilder: (context, child, progress) {
          if (progress == null) return child;
          return _loading();
        },
        errorBuilder: (context, error, stackTrace) {
          return _placeholder(Icons.broken_image);
        },
      ),
    );
  }

  Widget _loading() {
    return Container(
      height: 270,
      color: Colors.grey[300],
      child: const Center(child: CircularProgressIndicator()),
    );
  }

  Widget _placeholder(IconData icon) {
    return Container(
      height: 270,
      color: Colors.grey[300],
      child: Center(
        child: Icon(icon, size: 60),
      ),
    );
  }

  // 🔥 FIX PARSE PRICE (AMAN SEMUA FORMAT)
  int parsePrice(dynamic price) {
    if (price == null) return 0;

    if (price is int) return price;
    if (price is double) return price.round();

    final raw = price.toString();
    final cleaned = raw.replaceAll(RegExp(r'[^0-9]'), '');

    return int.tryParse(cleaned) ?? 0;
  }

  String formatPrice(dynamic price) {
    final p = parsePrice(price);
    return 'Rp ${p.toString().replaceAllMapped(
      RegExp(r'(\d)(?=(\d{3})+(?!\d))'),
      (m) => '${m[1]}.',
    )}';
  }

  @override
  Widget build(BuildContext context) {

    final product = safeMap(widget.product);

    // 🔥 DEBUG BIAR JELAS
    print("FULL PRODUCT DATA: $product");
    print("PRICE RAW: ${product['price']}");

    if (product.isEmpty) {
      return const Scaffold(
        body: Center(child: Text('Produk tidak ditemukan')),
      );
    }

    final views = product['views'] ?? 0;

    return Scaffold(
      appBar: AppBar(title: const Text('Detail Produk')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            // 🔥 GAMBAR
            buildImage(safe(product['image_url'])),

            const SizedBox(height: 20),

            // 🔥 NAMA
            Text(
              safe(product['name'], 'Nama Produk'),
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 10),

            // 🔥 HARGA (FIX)
            Text(
              product['price'] == null
                  ? 'Harga tidak tersedia'
                  : formatPrice(product['price']),
              style: const TextStyle(
                fontSize: 18,
                color: Colors.blue,
              ),
            ),

            const SizedBox(height: 8),

            // 👁️ VIEWS
            Row(
              children: [
                const Icon(Icons.remove_red_eye, size: 16, color: Colors.grey),
                const SizedBox(width: 5),
                Text(
                  '$views dilihat',
                  style: TextStyle(
                    fontSize: 13,
                    color: views > 50 ? Colors.red : Colors.black54,
                    fontWeight: views > 50 ? FontWeight.bold : FontWeight.normal,
                  ),
                ),
                if (views > 50) ...[
                  const SizedBox(width: 6),
                  const Text('🔥'),
                ]
              ],
            ),

            const SizedBox(height: 10),

            // 🔥 STOK
            Text('Stok: ${safe(product['stock'], '0')}'),

            const SizedBox(height: 20),

            const Text(
              'Deskripsi',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 8),

            Text(
              safe(product['description'], 'Tidak ada deskripsi'),
            ),

            const SizedBox(height: 30),

            // 🔥 BUTTON CART
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () async {

                  if (product['id'] == null) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Produk tidak valid')),
                    );
                    return;
                  }

                  await CartService.addToCart(product);

                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('${safe(product['name'])} ditambahkan'),
                    ),
                  );
                },
                child: const Text('Tambah ke Keranjang'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}