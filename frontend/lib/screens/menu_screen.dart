// screens/menu_screen.dart
// Halaman list menu per kategori

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:frontend/models/menu_model.dart';
import 'package:frontend/providers/keranjang_provider.dart';
import 'package:frontend/services/api_service.dart';

class MenuScreen extends StatefulWidget {
  final String kategori;

  const MenuScreen({super.key, required this.kategori});

  @override
  State<MenuScreen> createState() => _MenuScreenState();
}

class _MenuScreenState extends State<MenuScreen> {
  List<MenuModel> _menuList = [];
  List<MenuModel> _filteredList = [];
  bool _isLoading = true;
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadMenu();
  }

  // READ - Ambil menu dari API
  Future<void> _loadMenu() async {
    try {
      final data = await ApiService.getMenuByKategori(widget.kategori);
      setState(() {
        _menuList = data;
        _filteredList = data;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  // Filter menu berdasarkan pencarian
  void _cariMenu(String keyword) {
    setState(() {
      _filteredList = _menuList
          .where((m) => m.nama.toLowerCase().contains(keyword.toLowerCase()))
          .toList();
    });
  }

  // Format harga ke Rupiah
  String formatHarga(int harga) {
    return 'Rp ${harga.toString().replaceAllMapped(
          RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
          (m) => '${m[1]}.',
        )}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFFE8601A),
        title: Text(
          widget.kategori == 'berat'
              ? 'Makan Berat'
              : widget.kategori == 'ringan'
                  ? 'Makanan Ringan'
                  : 'Minuman',
          style: const TextStyle(color: Colors.white),
        ),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      backgroundColor: const Color(0xFFFFF3E0),
      body: Column(
        children: [
          // Search bar
          Padding(
            padding: const EdgeInsets.all(10),
            child: TextField(
              controller: _searchController,
              onChanged: _cariMenu,
              decoration: InputDecoration(
                hintText: 'Cari menu...',
                prefixIcon: const Icon(Icons.search),
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),

          // List menu
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _filteredList.isEmpty
                    ? const Center(child: Text('Menu tidak ditemukan'))
                    : ListView.builder(
                        itemCount: _filteredList.length,
                        itemBuilder: (context, index) {
                          final menu = _filteredList[index];
                          return _buildMenuCard(context, menu);
                        },
                      ),
          ),
        ],
      ),
    );
  }

  Widget _buildMenuCard(BuildContext context, MenuModel menu) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      child: ListTile(
        // Thumbnail menu
        leading: Container(
          width: 50,
          height: 50,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            gradient: const LinearGradient(
              colors: [Color(0xFFD4A96E), Color(0xFF8B5E3C)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: const Icon(Icons.rice_bowl, color: Colors.white),
        ),
        title: Text(
          menu.nama,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
        ),
        subtitle: Text(
          formatHarga(menu.harga),
          style: const TextStyle(
            color: Color(0xFFE8601A),
            fontWeight: FontWeight.bold,
          ),
        ),
        trailing: ElevatedButton(
          onPressed: () {
            // CREATE - Tambah ke keranjang
            context.read<KeranjangProvider>().tambahItem(menu);
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('${menu.nama} ditambahkan ke keranjang!'),
                backgroundColor: const Color(0xFFE8601A),
                duration: const Duration(seconds: 1),
              ),
            );
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFFE8601A),
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 12),
          ),
          child: const Text('+ Pesan'),
        ),
      ),
    );
  }
}