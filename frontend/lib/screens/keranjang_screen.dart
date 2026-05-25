// screens/keranjang_screen.dart
// Halaman keranjang belanja

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:frontend/providers/keranjang_provider.dart';
import 'package:frontend/services/api_service.dart';

class KeranjangScreen extends StatefulWidget {
  const KeranjangScreen({super.key});

  @override
  State<KeranjangScreen> createState() => _KeranjangScreenState();
}

class _KeranjangScreenState extends State<KeranjangScreen> {
  final TextEditingController _catatanController = TextEditingController();

  // Format harga ke Rupiah
  String formatHarga(int harga) {
    return 'Rp ${harga.toString().replaceAllMapped(
          RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
          (m) => '${m[1]}.',
        )}';
  }

  // CREATE - Checkout pesanan
  Future<void> _checkout(KeranjangProvider keranjang) async {
    // Ambil siswa_id dari shared preferences
    final prefs = await SharedPreferences.getInstance();
    final siswaId = prefs.getInt('siswa_id') ?? 1;

    // Siapkan items buat dikirim ke API
    final items = keranjang.items.map((item) => {
      'menu_id': item.menu.id,
      'jumlah': item.jumlah,
      'harga': item.menu.harga,
    }).toList();

    final berhasil = await ApiService.checkout(
      siswaId,
      _catatanController.text,
      items,
    );

    if (berhasil) {
      keranjang.kosongkanKeranjang();
      _catatanController.clear();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Pesanan berhasil dibuat!'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Gagal membuat pesanan, coba lagi!'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFFE8601A),
        title: const Text(
          'Keranjang',
          style: TextStyle(color: Colors.white),
        ),
        actions: [
          // DELETE - Kosongkan keranjang
          IconButton(
            icon: const Icon(Icons.delete, color: Colors.white),
            onPressed: () {
              context.read<KeranjangProvider>().kosongkanKeranjang();
            },
          ),
        ],
      ),
      backgroundColor: const Color(0xFFFFF3E0),
      body: Consumer<KeranjangProvider>(
        builder: (context, keranjang, child) {
          if (keranjang.items.isEmpty) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.shopping_cart_outlined,
                      size: 80, color: Colors.grey),
                  SizedBox(height: 12),
                  Text(
                    'Keranjang masih kosong',
                    style: TextStyle(color: Colors.grey),
                  ),
                ],
              ),
            );
          }

          return Column(
            children: [
              // List item keranjang
              Expanded(
                child: ListView.builder(
                  itemCount: keranjang.items.length,
                  itemBuilder: (context, index) {
                    final item = keranjang.items[index];
                    return Card(
                      margin: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 4),
                      child: ListTile(
                        leading: Container(
                          width: 45,
                          height: 45,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(6),
                            gradient: const LinearGradient(
                              colors: [Color(0xFFD4A96E), Color(0xFF8B5E3C)],
                            ),
                          ),
                          child: const Icon(Icons.rice_bowl,
                              color: Colors.white, size: 20),
                        ),
                        title: Text(
                          item.menu.nama,
                          style: const TextStyle(
                              fontWeight: FontWeight.bold, fontSize: 13),
                        ),
                        subtitle: Text(
                          formatHarga(item.menu.harga),
                          style: const TextStyle(
                            color: Color(0xFFE8601A),
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            // UPDATE - Kurangi jumlah
                            InkWell(
                              onTap: () => keranjang.kurangiItem(item.menu),
                              child: Container(
                                width: 24,
                                height: 24,
                                decoration: BoxDecoration(
                                  border: Border.all(
                                      color: const Color(0xFFE8601A)),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: const Icon(Icons.remove,
                                    size: 14, color: Color(0xFFE8601A)),
                              ),
                            ),
                            Padding(
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 8),
                              child: Text(
                                '${item.jumlah}',
                                style: const TextStyle(
                                    fontWeight: FontWeight.bold),
                              ),
                            ),
                            // UPDATE - Tambah jumlah
                            InkWell(
                              onTap: () => keranjang.tambahItem(item.menu),
                              child: Container(
                                width: 24,
                                height: 24,
                                decoration: BoxDecoration(
                                  border: Border.all(
                                      color: const Color(0xFFE8601A)),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: const Icon(Icons.add,
                                    size: 14, color: Color(0xFFE8601A)),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),

              // Catatan & total & checkout
              Container(
                padding: const EdgeInsets.all(12),
                color: Colors.white,
                child: Column(
                  children: [
                    // Catatan
                    TextField(
                      controller: _catatanController,
                      decoration: InputDecoration(
                        hintText: 'Catatan untuk penjual...',
                        filled: true,
                        fillColor: const Color(0xFFFFF3E0),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: BorderSide.none,
                        ),
                      ),
                      maxLines: 2,
                    ),
                    const SizedBox(height: 10),

                    // Total
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          '${keranjang.totalItem} item',
                          style: const TextStyle(color: Colors.grey),
                        ),
                        Text(
                          formatHarga(keranjang.total),
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),

                    // Tombol Checkout
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: () => _checkout(keranjang),
                        icon: const Icon(Icons.credit_card),
                        label: Text(
                            'Checkout · ${formatHarga(keranjang.total)}'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFE8601A),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}