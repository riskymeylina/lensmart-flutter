// lib/screens/product/product_detail_screen.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:badges/badges.dart' as badges;
import '../../providers/keranjang_provider.dart';
import 'product_form_page.dart';

class ProductDetailScreen extends StatefulWidget {
  final Map<String, dynamic> product;

  const ProductDetailScreen({super.key, required this.product});

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  int _selectedImageIndex = 0;
  int _quantity = 1;
  int _selectedColorIndex = 0;

  // Thumbnail gambar (bisa diperluas nanti jika ada multiple images dari backend)
  late final List<String> _productImages;

  final List<Color> _colors = [
    const Color(0xFFD4A574), // beige
    const Color(0xFF2196F3), // blue
    const Color(0xFF8B4513), // brown
    const Color(0xFF757575), // grey
    const Color(0xFF4CAF50), // green
    const Color(0xFF66BB6A), // light green
  ];

  @override
  void initState() {
    super.initState();
    final String? mainImage = widget.product['image_url'] ?? widget.product['image'];

    // Untuk sekarang pakai 3 thumbnail: gambar utama + 2 fallback
    _productImages = [
      mainImage ?? 'https://via.placeholder.com/300', // Gambar utama dari backend
      'https://via.placeholder.com/300?text=Image+2',
      'https://via.placeholder.com/300?text=Image+3',
    ];
  }

  // Format harga aman dari String atau int
  String formatPrice(dynamic price) {
    if (price == null) return 'Rp 0';

    num priceNum;
    if (price is String) {
      // Hapus koma, titik, atau karakter lain
      String cleaned = price.replaceAll(RegExp(r'[.,\s]'), '');
      priceNum = num.tryParse(cleaned) ?? 0;
    } else if (price is num) {
      priceNum = price;
    } else {
      priceNum = 0;
    }

    // Format dengan titik sebagai pemisah ribuan
    String formatted = priceNum.toStringAsFixed(0);
    RegExp reg = RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))');
    return 'Rp ${formatted.replaceAllMapped(reg, (Match m) => '${m[1]}.')}';
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.product;
    final cartCount = context.watch<KeranjangProvider>().jumlah;

    final String name = p['name'] ?? 'Produk Tanpa Nama';
    final dynamic rawPrice = p['price'] ?? 0;
    final num originalPriceNum = num.tryParse(rawPrice.toString().replaceAll(RegExp(r'[.,\s]'), '')) ?? 0;
    final num discountedPriceNum = (originalPriceNum * 0.87).round(); // contoh diskon 13%
    final String category = p['category'] ?? 'Uncategorized';
    final String description = p['description'] ?? 'Tidak ada deskripsi tersedia.';

    final bool canEdit = p['id'] != null;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Product Details',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        actions: [
          // Tombol Edit
          if (canEdit)
            IconButton(
              icon: const Icon(Icons.edit, color: Colors.blue, size: 26),
              tooltip: 'Edit Produk',
              onPressed: () async {
                final result = await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => ProductFormPage(product: p),
                  ),
                );
                if (result == true && mounted) {
                  Navigator.pop(context, true); // Refresh list
                }
              },
            ),
          // Keranjang
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: badges.Badge(
              position: badges.BadgePosition.topEnd(top: -8, end: -6),
              badgeContent: Text(
                cartCount.toString(),
                style: const TextStyle(color: Colors.white, fontSize: 10),
              ),
              badgeStyle: const badges.BadgeStyle(badgeColor: Colors.red),
              child: IconButton(
                icon: const Icon(Icons.shopping_cart_outlined, color: Colors.black),
                onPressed: () => Navigator.pushNamed(context, '/cart'),
              ),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Gambar Utama
            Container(
              height: 340,
              width: double.infinity,
              color: Colors.grey.shade50,
              alignment: Alignment.center,
              child: Image.network(
                _productImages[_selectedImageIndex],
                fit: BoxFit.contain,
                errorBuilder: (_, __, ___) => const Icon(Icons.broken_image, size: 100, color: Colors.grey),
                loadingBuilder: (context, child, loadingProgress) {
                  if (loadingProgress == null) return child;
                  return const Center(child: CircularProgressIndicator());
                },
              ),
            ),

            const SizedBox(height: 12),

            // Thumbnails
            SizedBox(
              height: 70,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: _productImages.length,
                itemBuilder: (context, i) {
                  final isSelected = i == _selectedImageIndex;
                  return GestureDetector(
                    onTap: () => setState(() => _selectedImageIndex = i),
                    child: Container(
                      margin: const EdgeInsets.only(right: 12),
                      width: 60,
                      height: 60,
                      decoration: BoxDecoration(
                        border: Border.all(
                          color: isSelected ? Colors.orange : Colors.grey.shade300,
                          width: isSelected ? 2.5 : 1,
                        ),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(6),
                        child: Image.network(
                          _productImages[i],
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => Container(color: Colors.grey[200]),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),

            Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Category
                  Text(
                    category.toUpperCase(),
                    style: TextStyle(
                      color: Colors.orange.shade700,
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                      letterSpacing: 1.2,
                    ),
                  ),
                  const SizedBox(height: 8),

                  // Nama + Rating
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          name,
                          style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                        ),
                      ),
                      Row(
                        children: const [
                          Icon(Icons.star, color: Colors.amber, size: 20),
                          SizedBox(width: 4),
                          Text('4.5 (470)', style: TextStyle(fontSize: 15)),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Harga
                  Row(
                    children: [
                      Text(
                        formatPrice(discountedPriceNum),
                        style: const TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                          color: Colors.redAccent,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Text(
                        formatPrice(originalPriceNum),
                        style: TextStyle(
                          fontSize: 18,
                          color: Colors.grey.shade500,
                          decoration: TextDecoration.lineThrough,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 30),

                  // Warna
                  const Text('Items Color:', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 12),
                  Row(
                    children: _colors.asMap().entries.map((e) {
                      final i = e.key;
                      final color = e.value;
                      final isSelected = i == _selectedColorIndex;
                      return GestureDetector(
                        onTap: () => setState(() => _selectedColorIndex = i),
                        child: Container(
                          margin: const EdgeInsets.only(right: 16),
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: color,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: isSelected ? Colors.orange : Colors.transparent,
                              width: 3,
                            ),
                          ),
                          child: isSelected
                              ? const Icon(Icons.check, color: Colors.white, size: 20)
                              : null,
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 30),

                  // Deskripsi
                  const Text('Description', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 10),
                  Text(
                    description,
                    style: TextStyle(color: Colors.grey.shade700, height: 1.6, fontSize: 15),
                  ),
                  const SizedBox(height: 100),
                ],
              ),
            ),
          ],
        ),
      ),

      // Bottom Add to Cart
      bottomNavigationBar: Container(
        padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.08), blurRadius: 10)],
        ),
        child: SafeArea(
          child: Row(
            children: [
              // Quantity
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                decoration: BoxDecoration(color: Colors.grey.shade100, borderRadius: BorderRadius.circular(20)),
                child: Row(
                  children: [
                    IconButton(
                      onPressed: _quantity > 1 ? () => setState(() => _quantity--) : null,
                      icon: const Icon(Icons.remove),
                    ),
                    Text('$_quantity', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    IconButton(onPressed: () => setState(() => _quantity++), icon: const Icon(Icons.add)),
                  ],
                ),
              ),
              const SizedBox(width: 15),
              Expanded(
                child: ElevatedButton(
                  onPressed: () {
                    context.read<KeranjangProvider>().tambah();
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Produk berhasil ditambahkan ke keranjang!')),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFFDD096),
                    padding: const EdgeInsets.symmetric(vertical: 18),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                    elevation: 0,
                  ),
                  child: const Text(
                    'Add To Cart',
                    style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}