//lib/screens/home/home_page.dart
import 'package:flutter/material.dart';
import '../../services/auth_service.dart'; 

// Widgets untuk halaman Home
import 'widgets/custom_search_bar.dart';
import 'widgets/banner_section.dart';
import 'widgets/section_title.dart';
import 'widgets/category_chips.dart';
import 'widgets/product_grid.dart';
import 'widgets/filter_content.dart';

// Komponen global
import '../../widgets/custom/app_drawer.dart';
import '../../widgets/custom/custom_bottom_nav.dart';

class HomePage extends StatefulWidget {
  const HomePage({Key? key}) : super(key: key);

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  // 1. Inisialisasi Service
  final AuthService _authService = AuthService();
  
  int _selectedIndex = 0;
  String _selectedCategory = 'All';
  String _userName = 'User'; 
  final List<String> categories = ['All', 'Child', 'Men', 'Women', 'Dress', 'Unisex'];

  @override
  void initState() {
    super.initState();
    _loadUserData(); 
  }

  // 2. Gunakan AuthService untuk memuat data session
  Future<void> _loadUserData() async {
    try {
      // Kita bisa menambahkan helper method di AuthService atau ambil langsung
      // Untuk kesederhanaan, kita ambil dari session yang tersimpan
      final name = await _authService.getName(); // Pastikan method ini ada di AuthService
      
      if (mounted && name != null) {
        setState(() {
          _userName = name;
        });
      }
    } catch (e) {
      debugPrint("Error loading user data: $e");
    }
  }

  void _showFilter() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.8,
        minChildSize: 0.5,
        maxChildSize: 0.9,
        builder: (_, controller) => Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          ),
          child: SingleChildScrollView(
            controller: controller,
            child: const FilterContent(),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: _buildAppBar(),
      drawer: const AppDrawer(),
      body: RefreshIndicator(
        onRefresh: _loadUserData, // Lebih simpel
        color: const Color(0xFFFDD096),
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(), 
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Welcome Section
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Halo, $_userName',
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        fontFamily: 'TomatoGrotesk',
                        color: Colors.black,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),

              CustomSearchBar(onFilterPressed: _showFilter),
              const BannerSection(),
              const SizedBox(height: 24),
              const SectionTitle("Let's Get Started!"),
              const SizedBox(height: 16),

              CategoryChips(
                categories: categories,
                selected: _selectedCategory,
                onSelected: (cat) {
                  setState(() => _selectedCategory = cat);
                },
              ),

              const SizedBox(height: 20),
              const ProductGrid(),
              const SizedBox(height: 100),
            ],
          ),
        ),
      ),
      bottomNavigationBar: CustomBottomNav(
        currentIndex: _selectedIndex,
        onTap: (index) {
          setState(() => _selectedIndex = index);
          if (index == 0) _loadUserData();
        },
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: Colors.white,
      elevation: 0,
      centerTitle: true,
      leading: Builder(
        builder: (context) => IconButton(
          icon: const Icon(Icons.menu, color: Colors.black),
          onPressed: () => Scaffold.of(context).openDrawer(),
        ),
      ),
      title: const Text(
        'LensMart',
        style: TextStyle(
          color: Colors.black,
          fontWeight: FontWeight.bold,
          fontFamily: 'TomatoGrotesk',
          fontSize: 20,
        ),
      ),
      actions: [
        IconButton(
          icon: const Icon(Icons.notifications_outlined, color: Colors.black),
          onPressed: () => Navigator.pushNamed(context, '/notifications'),
        ),
        const SizedBox(width: 8),
      ],
    );
  }
}