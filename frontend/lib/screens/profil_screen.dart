// screens/profil_screen.dart
// Halaman profil siswa

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:frontend/models/siswa_model.dart';
import 'package:frontend/services/api_service.dart';

class ProfilScreen extends StatefulWidget {
  const ProfilScreen({super.key});

  @override
  State<ProfilScreen> createState() => _ProfilScreenState();
}

class _ProfilScreenState extends State<ProfilScreen> {
  SiswaModel? _siswa;
  bool _isLoading = true;

  // Controller buat form edit
  final _namaController = TextEditingController();
  final _kelasController = TextEditingController();
  final _ruanganController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadProfil();
  }

  // READ - Ambil data profil siswa
  Future<void> _loadProfil() async {
    final prefs = await SharedPreferences.getInstance();
    final siswaId = prefs.getInt('siswa_id') ?? 1;

    try {
      final data = await ApiService.getSiswa(siswaId);
      setState(() {
        _siswa = data;
        _namaController.text = data.nama;
        _kelasController.text = data.kelas;
        _ruanganController.text = data.ruangan;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  // UPDATE - Edit profil siswa
  Future<void> _editProfil() async {
    final prefs = await SharedPreferences.getInstance();
    final siswaId = prefs.getInt('siswa_id') ?? 1;

    // Tampilkan dialog edit
    await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Edit Profil'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _namaController,
              decoration: const InputDecoration(labelText: 'Nama'),
            ),
            TextField(
              controller: _kelasController,
              decoration: const InputDecoration(labelText: 'Kelas'),
            ),
            TextField(
              controller: _ruanganController,
              decoration: const InputDecoration(labelText: 'Ruangan'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () async {
              final berhasil = await ApiService.editSiswa(siswaId, {
                'nama': _namaController.text,
                'kelas': _kelasController.text,
                'ruangan': _ruanganController.text,
              });

              if (berhasil) {
                _loadProfil(); // reload profil
                if (mounted) Navigator.pop(context);
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Profil berhasil diupdate!'),
                      backgroundColor: Colors.green,
                    ),
                  );
                }
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFE8601A),
              foregroundColor: Colors.white,
            ),
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFFE8601A),
        title: const Text(
          'Profil Saya',
          style: TextStyle(color: Colors.white),
        ),
        actions: [
          // UPDATE - Tombol edit profil
          IconButton(
            icon: const Icon(Icons.edit, color: Colors.white),
            onPressed: _editProfil,
          ),
        ],
      ),
      backgroundColor: const Color(0xFFFFF3E0),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _siswa == null
              ? const Center(child: Text('Data siswa tidak ditemukan'))
              : SingleChildScrollView(
                  child: Column(
                    children: [
                      // Header profil
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(vertical: 24),
                        color: const Color(0xFFE8601A),
                        child: Column(
                          children: [
                            // Avatar
                            Container(
                              width: 80,
                              height: 80,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: Colors.white.withOpacity(0.3),
                              ),
                              child: const Icon(
                                Icons.person,
                                size: 50,
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(height: 10),
                            Text(
                              _siswa!.nama,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              'ID: ${_siswa!.id.toString().padLeft(7, '0')}',
                              style: const TextStyle(
                                color: Colors.white70,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 12),

                      // Info siswa
                      Container(
                        margin: const EdgeInsets.symmetric(horizontal: 12),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: Colors.grey.shade200),
                        ),
                        child: Column(
                          children: [
                            _buildInfoRow(
                              Icons.school,
                              'Kelas',
                              _siswa!.kelas,
                            ),
                            const Divider(height: 1),
                            _buildInfoRow(
                              Icons.door_front_door,
                              'Ruangan',
                              _siswa!.ruangan,
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 12),

                      // Tombol keluar
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        child: SizedBox(
                          width: double.infinity,
                          child: OutlinedButton.icon(
                            onPressed: () {
                              // Nanti bisa tambah logic logout
                            },
                            icon: const Icon(Icons.logout, color: Colors.red),
                            label: const Text(
                              'Keluar',
                              style: TextStyle(color: Colors.red),
                            ),
                            style: OutlinedButton.styleFrom(
                              side: const BorderSide(color: Colors.red),
                              padding:
                                  const EdgeInsets.symmetric(vertical: 12),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          Icon(icon, color: const Color(0xFFE8601A), size: 20),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(color: Colors.grey, fontSize: 11),
              ),
              Text(
                value,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}