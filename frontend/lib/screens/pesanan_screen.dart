// screens/pesanan_screen.dart
// Halaman riwayat pesanan

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:frontend/models/pesanan_model.dart';
import 'package:frontend/services/api_service.dart';

class PesananScreen extends StatefulWidget {
  const PesananScreen({super.key});

  @override
  State<PesananScreen> createState() => _PesananScreenState();
}

class _PesananScreenState extends State<PesananScreen> {
  List<PesananModel> _pesananList = [];
  List<PesananModel> _filteredList = [];
  bool _isLoading = true;
  String _filterStatus = 'semua';

  @override
  void initState() {
    super.initState();
    _loadPesanan();
  }

  // READ - Ambil semua pesanan
  Future<void> _loadPesanan() async {
    final prefs = await SharedPreferences.getInstance();
    final siswaId = prefs.getInt('siswa_id') ?? 1;

    try {
      final data = await ApiService.getPesanan(siswaId);
      setState(() {
        _pesananList = data;
        _filteredList = data;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  // Filter pesanan berdasarkan status
  void _filterPesanan(String status) {
    setState(() {
      _filterStatus = status;
      if (status == 'semua') {
        _filteredList = _pesananList;
      } else {
        _filteredList =
            _pesananList.where((p) => p.status == status).toList();
      }
    });
  }

  // DELETE - Hapus pesanan
  Future<void> _hapusPesanan(int id) async {
    // Konfirmasi dulu sebelum hapus
    final konfirmasi = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus Pesanan'),
        content: const Text('Yakin mau hapus pesanan ini?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (konfirmasi == true) {
      final berhasil = await ApiService.hapusPesanan(id);
      if (berhasil) {
        _loadPesanan(); // reload list
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Pesanan berhasil dihapus!'),
              backgroundColor: Colors.green,
            ),
          );
        }
      }
    }
  }

  // Warna badge status
  Color _warnaStatus(String status) {
    switch (status) {
      case 'selesai':
        return Colors.green;
      case 'diproses':
        return Colors.orange;
      case 'dibatalkan':
        return Colors.red;
      default:
        return Colors.grey;
    }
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
        title: const Text(
          'Riwayat Pesanan',
          style: TextStyle(color: Colors.white),
        ),
      ),
      backgroundColor: const Color(0xFFFFF3E0),
      body: Column(
        children: [
          // Filter status
          Padding(
            padding: const EdgeInsets.all(10),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _buildFilterBtn('semua', 'Semua'),
                  const SizedBox(width: 6),
                  _buildFilterBtn('selesai', 'Selesai'),
                  const SizedBox(width: 6),
                  _buildFilterBtn('diproses', 'Diproses'),
                  const SizedBox(width: 6),
                  _buildFilterBtn('dibatalkan', 'Dibatalkan'),
                ],
              ),
            ),
          ),

          // List pesanan
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _filteredList.isEmpty
                    ? const Center(
                        child: Text('Belum ada pesanan'))
                    : RefreshIndicator(
                        onRefresh: _loadPesanan,
                        child: ListView.builder(
                          itemCount: _filteredList.length,
                          itemBuilder: (context, index) {
                            final pesanan = _filteredList[index];
                            return _buildPesananCard(pesanan);
                          },
                        ),
                      ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterBtn(String status, String label) {
    final isActive = _filterStatus == status;
    return GestureDetector(
      onTap: () => _filterPesanan(status),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        decoration: BoxDecoration(
          color: isActive ? const Color(0xFFE8601A) : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: const Color(0xFFE8601A)),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isActive ? Colors.white : const Color(0xFFE8601A),
            fontSize: 12,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  Widget _buildPesananCard(PesananModel pesanan) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header — nomor pesanan & status
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '#ORD-${pesanan.id.toString().padLeft(3, '0')}',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: _warnaStatus(pesanan.status).withOpacity(0.15),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    pesanan.status,
                    style: TextStyle(
                      color: _warnaStatus(pesanan.status),
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),

            // Isi pesanan
            Text(
              pesanan.isiPesanan ?? '-',
              style: const TextStyle(color: Colors.grey, fontSize: 12),
            ),
            const SizedBox(height: 8),

            // Total & tombol
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  formatHarga(pesanan.total),
                  style: const TextStyle(
                    color: Color(0xFFE8601A),
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Row(
                  children: [
                    OutlinedButton(
                      onPressed: () {},
                      style: OutlinedButton.styleFrom(
                        foregroundColor: const Color(0xFFE8601A),
                        side: const BorderSide(color: Color(0xFFE8601A)),
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                        minimumSize: const Size(0, 30),
                      ),
                      child: const Text('Detail', style: TextStyle(fontSize: 11)),
                    ),
                    const SizedBox(width: 6),
                    // DELETE
                    OutlinedButton(
                      onPressed: () => _hapusPesanan(pesanan.id),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.red,
                        side: const BorderSide(color: Colors.red),
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                        minimumSize: const Size(0, 30),
                      ),
                      child: const Text('Hapus', style: TextStyle(fontSize: 11)),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}