// lib/screens/product/product_list_screen.dart

import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:badges/badges.dart' as badges;
import '../../services/product_service.dart';
import '../../providers/keranjang_provider.dart';
import 'product_detail_screen.dart';
import 'product_form_page.dart';

class ProductListScreen extends StatefulWidget {
  final String title;
  const ProductListScreen({super.key, required this.title});

  @override
  State<ProductListScreen> createState() => _ProductListScreenState();
}

class _ProductListScreenState extends State<ProductListScreen> {
  final ProductService _productService = ProductService();
  late Future<List<Map<String, dynamic>>> _productsFuture;

  int _selectedFilter = 0;
  final List<String> _filters = [
    'Crazy Deals',
    'Budget Buys',
    'Best Offer',
    'Women',
    'Dress',
    'Unisex',
  ];
  bool _isListView = false;
  final Set<String> _liked = <String>{};

  // State untuk filter & sort
  String _selectedGender = 'Male';
  String _selectedSort = 'Popularity';
  List<String> _selectedBrands = [];
  List<String> _selectedCategories = [];
  List<String> _selectedSizes = [];
  RangeValues _priceRange = const RangeValues(50, 270);

  @override
  void initState() {
    super.initState();
    _refreshProducts();
  }

  void _refreshProducts() {
    setState(() {
      _productsFuture = _fetchProducts();
    });
  }

  Future<List<Map<String, dynamic>>> _fetchProducts() async {
    try {
      final response = await _productService.getProducts();
      if (response.statusCode == 200) {
        final dynamic jsonResponse = json.decode(response.body);

        List<dynamic> dataList;

        if (jsonResponse is List) {
          dataList = jsonResponse;
        } else if (jsonResponse is Map<String, dynamic> && jsonResponse.containsKey('data')) {
          final dynamic data = jsonResponse['data'];
          if (data is List) {
            dataList = data;
          } else {
            throw Exception('Field "data" bukan List');
          }
        } else {
          throw Exception('Format JSON tidak didukung');
        }

        return dataList.map((e) => Map<String, dynamic>.from(e as Map)).toList();
      } else {
        throw Exception('Gagal memuat produk: ${response.statusCode}');
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error loading products: $e')),
        );
      }
      return [];
    }
  }

  Future<void> _deleteProduct(String id) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus Produk'),
        content: const Text('Apakah Anda yakin ingin menghapus produk ini?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Batal')),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Hapus', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirm == true) {
      try {
        final response = await _productService.deleteProduct(id);
        if (response.statusCode == 200 || response.statusCode == 204) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Produk berhasil dihapus')),
          );
          _refreshProducts();
        }
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal menghapus: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final cartCount = context.watch<KeranjangProvider>().jumlah;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        title: Container(
          height: 40,
          decoration: BoxDecoration(
            color: const Color(0xFFF5F5F5),
            borderRadius: BorderRadius.circular(8),
          ),
          child: const TextField(
            decoration: InputDecoration(
              hintText: 'Search Products',
              hintStyle: TextStyle(fontFamily: 'TomatoGrotesk', fontSize: 14, color: Colors.grey),
              prefixIcon: Icon(Icons.search, color: Colors.grey, size: 20),
              border: InputBorder.none,
              contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 0),
              isDense: true,
            ),
            style: TextStyle(fontFamily: 'TomatoGrotesk', fontSize: 14),
            textAlignVertical: TextAlignVertical.center,
          ),
        ),
        actions: [
          IconButton(
            icon: Icon(_isListView ? Icons.grid_view : Icons.view_list, color: Colors.black),
            onPressed: () => setState(() => _isListView = !_isListView),
          ),
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: badges.Badge(
              position: badges.BadgePosition.topEnd(top: 0, end: 0),
              badgeStyle: const badges.BadgeStyle(badgeColor: Colors.red, padding: EdgeInsets.all(5)),
              badgeContent: Text(
                cartCount.toString(),
                style: const TextStyle(fontFamily: 'TomatoGrotesk', color: Colors.white, fontSize: 9, fontWeight: FontWeight.bold),
              ),
              child: IconButton(
                icon: const Icon(Icons.shopping_cart_outlined, color: Colors.black),
                onPressed: () => Navigator.pushNamed(context, '/cart'),
              ),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          // Filter Chips
          Container(
            height: 50,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.white,
              border: Border(bottom: BorderSide(color: Colors.grey.shade200, width: 1)),
            ),
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: _filters.length,
              separatorBuilder: (_, __) => const SizedBox(width: 10),
              itemBuilder: (context, i) {
                final isSelected = i == _selectedFilter;
                return GestureDetector(
                  onTap: () => setState(() => _selectedFilter = i),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    decoration: BoxDecoration(
                      color: isSelected ? const Color(0xFFFFD794) : Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: isSelected ? const Color(0xFFFFD794) : Colors.grey.shade300),
                    ),
                    child: Text(
                      _filters[i],
                      style: const TextStyle(fontFamily: 'TomatoGrotesk', fontSize: 14, fontWeight: FontWeight.w600, color: Colors.black),
                    ),
                  ),
                );
              },
            ),
          ),
          // Products
          Expanded(
            child: FutureBuilder<List<Map<String, dynamic>>>(
              future: _productsFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snapshot.hasError) {
                  return Center(child: Text('Error: ${snapshot.error}'));
                }
                if (!snapshot.hasData || snapshot.data!.isEmpty) {
                  return const Center(child: Text('Belum ada produk'));
                }
                final products = snapshot.data!;
                return _isListView ? _buildListView(products) : _buildGridView(products);
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: const Color(0xFFFDD096),
        onPressed: () async {
          final result = await Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const ProductFormPage()),
          );
          if (result == true) _refreshProducts();
        },
        child: const Icon(Icons.add, color: Colors.black),
      ),
      bottomNavigationBar: _buildBottomNav(),
    );
  }

  Widget _buildGridView(List<Map<String, dynamic>> products) {
    return GridView.builder(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 80),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 0.85,
      ),
      itemCount: products.length,
      itemBuilder: (_, i) => _buildCard(products[i]),
    );
  }

  Widget _buildListView(List<Map<String, dynamic>> products) {
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 80),
      itemCount: products.length,
      itemBuilder: (_, i) {
        final p = products[i];
        final String productId = p['id']?.toString() ?? '';
        return GestureDetector(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => ProductDetailScreen(product: p)),
            ).then((_) => _refreshProducts());
          },
          child: Card(
            elevation: 2,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            margin: const EdgeInsets.only(bottom: 12),
            child: Row(
              children: [
                ClipRRect(
                  borderRadius: const BorderRadius.horizontal(left: Radius.circular(12)),
                  child: Image.network(
                    p['image_url'] ?? p['image'] ?? '',
                    width: 120,
                    height: 140,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(
                      width: 120,
                      height: 140,
                      color: Colors.grey[200],
                      child: const Icon(Icons.image_not_supported),
                    ),
                  ),
                ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          p['name'] ?? 'Tanpa Nama',
                          style: const TextStyle(fontFamily: 'TomatoGrotesk', fontSize: 15, fontWeight: FontWeight.w600),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 4),
                        if (p['category'] != null)
                          Text(p['category'], style: TextStyle(fontSize: 13, color: Colors.grey.shade600)),
                        const SizedBox(height: 8),
                        Text(
                          'Rp ${p['price'] ?? 0}',
                          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.red),
                        ),
                      ],
                    ),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.delete, color: Colors.red),
                  onPressed: () => _deleteProduct(productId),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildCard(Map<String, dynamic> p) {
    final String productId = p['id']?.toString() ?? '';

    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => ProductDetailScreen(product: p)),
        ).then((_) => _refreshProducts());
      },
      child: Card(
        elevation: 3,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Stack(
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ClipRRect(
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
                  child: Image.network(
                    p['image_url'] ?? p['image'] ?? '',
                    height: 140,
                    width: double.infinity,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(
                      height: 140,
                      color: Colors.grey[200],
                      child: const Icon(Icons.image_not_supported, size: 50, color: Colors.grey),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        p['name'] ?? 'Tanpa Nama',
                        style: const TextStyle(fontFamily: 'TomatoGrotesk', fontSize: 14, fontWeight: FontWeight.w600),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 6),
                      if (p['category'] != null)
                        Text(p['category'], style: TextStyle(fontSize: 12, color: Colors.grey.shade600)),
                      const SizedBox(height: 8),
                      Text(
                        'Rp ${p['price'] ?? 0}',
                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.red),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            Positioned(
              top: 8,
              right: 8,
              child: IconButton(
                icon: const Icon(Icons.delete_outline, color: Colors.red, size: 24),
                style: IconButton.styleFrom(backgroundColor: Colors.white.withOpacity(0.9)),
                onPressed: () => _deleteProduct(productId),
              ),
            ),
            Positioned(
              top: 8,
              left: 8,
              child: GestureDetector(
                onTap: () => setState(() => _liked.contains(productId) ? _liked.remove(productId) : _liked.add(productId)),
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                  child: Icon(
                    _liked.contains(productId) ? Icons.favorite : Icons.favorite_border,
                    size: 20,
                    color: _liked.contains(productId) ? Colors.red : Colors.grey.shade700,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBottomNav() {
    return Container(
      height: 70,
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: Colors.grey.shade200, width: 1)),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 8, offset: const Offset(0, -2))],
      ),
      child: Row(
        children: [
          Expanded(child: _buildBottomNavItem(Icons.person_outline, 'GENDER', _showGenderModal)),
          Container(width: 1, color: Colors.grey.shade300),
          Expanded(child: _buildBottomNavItem(Icons.arrow_upward, 'SORT', _showSortModal)),
          Container(width: 1, color: Colors.grey.shade300),
          Expanded(child: _buildBottomNavItem(Icons.filter_list, 'FILTER', _showFilterModal)),
        ],
      ),
    );
  }

  Widget _buildBottomNavItem(IconData icon, String label, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 24, color: Colors.black87),
          const SizedBox(height: 6),
          Text(
            label,
            style: const TextStyle(
              fontFamily: 'TomatoGrotesk',
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: Colors.black87,
            ),
          ),
        ],
      ),
    );
  }

  // Modal GENDER - Kotak rapi, rata tengah, spasi sama
  void _showGenderModal() {
    final genders = ['Male', 'Female', 'Unisex'];
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(25))),
      builder: (_) => StatefulBuilder(
        builder: (context, setModalState) {
          return Container(
            height: MediaQuery.of(context).size.height * 0.5,
            padding: const EdgeInsets.all(24),
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Gender', style: TextStyle(fontFamily: 'TomatoGrotesk', fontSize: 22, fontWeight: FontWeight.bold)),
                    IconButton(icon: const Icon(Icons.close), onPressed: () => Navigator.pop(context)),
                  ],
                ),
                const SizedBox(height: 40),
                Wrap(
                  spacing: 16,
                  runSpacing: 16,
                  alignment: WrapAlignment.center,
                  children: genders.map((g) {
                    final selected = _selectedGender == g;
                    return GestureDetector(
                      onTap: () {
                        setModalState(() => _selectedGender = g);
                        setState(() {});
                        Navigator.pop(context);
                      },
                      child: Container(
                        width: 100,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        decoration: BoxDecoration(
                          color: selected ? const Color(0xFFFFD794) : Colors.white,
                          borderRadius: BorderRadius.circular(30),
                          border: Border.all(color: selected ? const Color(0xFFFFD794) : Colors.grey.shade300, width: 1.5),
                        ),
                        child: Text(
                          g,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontFamily: 'TomatoGrotesk',
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: selected ? Colors.black : Colors.black,
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  // Modal SORT - Horizontal pill seperti gambar
  void _showSortModal() {
    final sorts = ['Necklace', 'Earrings', 'Bracelet', 'Ring'];
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(25))),
      builder: (_) => StatefulBuilder(
        builder: (context, setModalState) {
          return Container(
            height: MediaQuery.of(context).size.height * 0.4,
            padding: const EdgeInsets.all(24),
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('SORT BY', style: TextStyle(fontFamily: 'TomatoGrotesk', fontSize: 22, fontWeight: FontWeight.bold)),
                    IconButton(icon: const Icon(Icons.close), onPressed: () => Navigator.pop(context)),
                  ],
                ),
                const SizedBox(height: 40),
                Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  alignment: WrapAlignment.center,
                  children: sorts.map((s) {
                    final selected = _selectedSort == s;
                    return GestureDetector(
                      onTap: () {
                        setModalState(() => _selectedSort = s);
                        setState(() {});
                        Navigator.pop(context);
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 14),
                        decoration: BoxDecoration(
                          color: selected ? const Color(0xFFFFD794) : Colors.white,
                          borderRadius: BorderRadius.circular(30),
                          border: Border.all(color: selected ? const Color(0xFFFFD794) : Colors.grey.shade300, width: 1.5),
                        ),
                        child: Text(
                          s,
                          style: TextStyle(
                            fontFamily: 'TomatoGrotesk',
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: selected ? Colors.black : Colors.black,
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  // Modal FILTER - Tetap seperti sebelumnya (sudah sesuai gambar)
  void _showFilterModal() {
    final brands = ['Adidas', 'Reebok', 'Zara', 'Gucci', 'Vogue', 'Nike', 'Puma'];
    final categories = ['All', 'Child', 'Men', 'Women', 'Dress', 'Jackets', 'Jeans'];
    final sizes = ['Small', 'Medium', 'Large', 'XL', '2XL'];

    RangeValues currentRange = _priceRange;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(25))),
      builder: (_) => StatefulBuilder(
        builder: (context, setModalState) {
          return Container(
            height: MediaQuery.of(context).size.height * 0.9,
            padding: const EdgeInsets.all(20),
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Filters', style: TextStyle(fontFamily: 'TomatoGrotesk', fontSize: 22, fontWeight: FontWeight.bold)),
                    IconButton(icon: const Icon(Icons.close), onPressed: () => Navigator.pop(context)),
                  ],
                ),
                const SizedBox(height: 20),
                Expanded(
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildFilterSection('Brands', brands, _selectedBrands, (v) => setModalState(() => _toggleSelection(_selectedBrands, v))),
                        const SizedBox(height: 30),
                        _buildFilterSection('Categories:', categories, _selectedCategories, (v) => setModalState(() => _toggleSelection(_selectedCategories, v))),
                        const SizedBox(height: 30),
                        _buildFilterSection('Size:', sizes, _selectedSizes, (v) => setModalState(() => _toggleSelection(_selectedSizes, v))),
                        const SizedBox(height: 30),
                        const Text('Price:', style: TextStyle(fontFamily: 'TomatoGrotesk', fontSize: 18, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 12),
                        RangeSlider(
                          values: currentRange,
                          min: 50.0,
                          max: 270.0,
                          divisions: 22,
                          labels: RangeLabels('Rp ${currentRange.start.round()}', 'Rp ${currentRange.end.round()}'),
                          activeColor: const Color(0xFFFFD794),
                          inactiveColor: Colors.grey.shade300,
                          onChanged: (RangeValues values) {
                            setModalState(() => currentRange = values);
                          },
                        ),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text('Rp 50', style: const TextStyle(color: Colors.red)),
                            Text('Rp 270', style: const TextStyle(color: Colors.red)),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () {
                          setModalState(() {
                            _selectedBrands.clear();
                            _selectedCategories.clear();
                            _selectedSizes.clear();
                            currentRange = const RangeValues(50, 270);
                          });
                          setState(() {});
                          Navigator.pop(context);
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.grey.shade200,
                          foregroundColor: Colors.black,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
                        ),
                        child: const Text('Reset', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 16)),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () {
                          setState(() {
                            _priceRange = currentRange;
                          });
                          Navigator.pop(context);
                          // TODO: Apply filter
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFFFD794),
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
                        ),
                        child: const Text('Apply', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 16)),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
              ],
            ),
          );
        },
      ),
    );
  }

  void _toggleSelection(List<String> list, String value) {
    if (list.contains(value)) {
      list.remove(value);
    } else {
      list.add(value);
    }
  }

  Widget _buildFilterSection(String title, List<String> options, List<String> selected, Function(String) onTap) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(title, style: const TextStyle(fontFamily: 'TomatoGrotesk', fontSize: 18, fontWeight: FontWeight.bold)),
            TextButton(
              onPressed: () {},
              child: const Text('See All', style: TextStyle(color: Colors.red, fontSize: 14, fontWeight: FontWeight.w600)),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: options.map((option) {
            final isSelected = selected.contains(option);
            return GestureDetector(
              onTap: () => onTap(option),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                decoration: BoxDecoration(
                  color: isSelected ? const Color(0xFFFFD794) : Colors.white,
                  borderRadius: BorderRadius.circular(25),
                  border: Border.all(color: isSelected ? const Color(0xFFFFD794) : Colors.grey.shade300, width: 1.5),
                ),
                child: Text(
                  option,
                  style: TextStyle(
                    fontFamily: 'TomatoGrotesk',
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: isSelected ? Colors.white : Colors.black,
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }
}