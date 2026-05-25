// screens/home_screen.dart
// Halaman utama — tampil kategori menu

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:frontend/providers/keranjang_provider.dart';
import 'package:frontend/screens/menu_screen.dart';
import 'package:frontend/screens/keranjang_screen.dart';
import 'package:frontend/screens/pesanan_screen.dart';
import 'package:frontend/screens/profil_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;

  // Halaman untuk bottom nav
  final List<Widget> _pages = [
    const HomeContent(),
    const KeranjangScreen(),
    const PesananScreen(),
    const ProfilScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _pages[_currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        selectedItemColor: const Color(0xFFE8601A),
        unselectedItemColor: Colors.grey,
        type: BottomNavigationBarType.fixed,
        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        items: [
          const BottomNavigationBarItem(
            icon: Icon(Icons.home),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Consumer<KeranjangProvider>(
              builder: (context, keranjang, child) {
                return Badge(
                  // Tampilkan badge kalau ada item di keranjang
                  isLabelVisible: keranjang.totalItem > 0,
                  label: Text('${keranjang.totalItem}'),
                  child: const Icon(Icons.shopping_cart),
                );
              },
            ),
            label: 'Keranjang',
          ),
          const BottomNavigationBarItem(
            icon: Icon(Icons.receipt),
            label: 'Pesanan',
          ),
          const BottomNavigationBarItem(
            icon: Icon(Icons.person),
            label: 'Profil',
          ),
        ],
      ),
    );
  }
}

// Konten halaman Home
class HomeContent extends StatelessWidget {
  const HomeContent({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFFE8601A),
        title: const Text(
          'KantinExpress',
          style: TextStyle(color: Colors.white),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: Image.asset('assets/logo.png', width: 32),
          ),
        ],
      ),
      backgroundColor: const Color(0xFFFFF3E0),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Banner jam operasional
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.green,
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Row(
                children: [
                  Icon(Icons.access_time, color: Colors.white),
                  SizedBox(width: 8),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Jam Operasional',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        '07.00 - 15.00',
                        style: TextStyle(color: Colors.white70),
                      ),
                    ],
                  ),
                  Spacer(),
                  Text(
                    'BUKA',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              'Pilih Kategori',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 14,
                color: Colors.grey,
              ),
            ),
            const SizedBox(height: 8),

            // Card kategori Makan Berat
            _buildKategoriCard(
              context,
              judul: 'Makan Berat',
              subtitle: '6 menu',
              warna: const Color(0xFF8B5E3C),
              icon: Icons.rice_bowl,
              badgeColor: const Color(0xFFE8601A),
              kategori: 'berat',
            ),
            const SizedBox(height: 8),

            // Card kategori Makanan Ringan
            _buildKategoriCard(
              context,
              judul: 'Makanan Ringan',
              subtitle: '4 menu',
              warna: const Color(0xFFFF8F00),
              icon: Icons.cookie,
              badgeColor: const Color(0xFFFFB74D),
              kategori: 'ringan',
            ),
            const SizedBox(height: 8),

            // Card kategori Minuman
            _buildKategoriCard(
              context,
              judul: 'Minuman',
              subtitle: '5 menu',
              warna: const Color(0xFF0277BD),
              icon: Icons.local_drink,
              badgeColor: const Color(0xFF4FC3F7),
              kategori: 'minuman',
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildKategoriCard(
    BuildContext context, {
    required String judul,
    required String subtitle,
    required Color warna,
    required IconData icon,
    required Color badgeColor,
    required String kategori,
  }) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      child: Column(
        children: [
          // Gambar/icon kategori
          Container(
            width: double.infinity,
            height: 80,
            decoration: BoxDecoration(
              color: warna,
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(8),
              ),
            ),
            child: Icon(icon, color: Colors.white, size: 40),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: Row(
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      judul,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: badgeColor.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        subtitle,
                        style: TextStyle(color: badgeColor, fontSize: 11),
                      ),
                    ),
                  ],
                ),
                const Spacer(),
                ElevatedButton(
                  onPressed: () {
                    // Pindah ke halaman list menu
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => MenuScreen(kategori: kategori),
                      ),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: badgeColor,
                    foregroundColor: Colors.white,
                  ),
                  child: const Text('Lihat'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}