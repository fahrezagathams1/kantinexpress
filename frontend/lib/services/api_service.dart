// services/api_service.dart
// Semua koneksi ke API Node.js ada di sini
// Kayak axios di React

import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:frontend/models/menu_model.dart';
import 'package:frontend/models/siswa_model.dart';
import 'package:frontend/models/pesanan_model.dart';

class ApiService {
  // Ganti dengan IP kamu kalau test di HP fisik
  // Kalau pakai emulator Android pakai 10.0.2.2
  static const String baseUrl = 'http://localhost:3000/api';

  // =====================
  // MENU
  // =====================

  // READ - Ambil semua menu per kategori
  static Future<List<MenuModel>> getMenuByKategori(String kategori) async {
    final response = await http.get(
      Uri.parse('$baseUrl/menu/kategori/$kategori'),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      List list = data['data'];
      return list.map((e) => MenuModel.fromJson(e)).toList();
    } else {
      throw Exception('Gagal ambil menu');
    }
  }

  // CREATE - Tambah menu baru
  static Future<bool> tambahMenu(String nama, int harga, String kategori) async {
    final response = await http.post(
      Uri.parse('$baseUrl/menu'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'nama': nama, 'harga': harga, 'kategori': kategori}),
    );
    return response.statusCode == 201;
  }

  // UPDATE - Edit menu
  static Future<bool> editMenu(int id, Map<String, dynamic> data) async {
    final response = await http.put(
      Uri.parse('$baseUrl/menu/$id'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(data),
    );
    return response.statusCode == 200;
  }

  // DELETE - Hapus menu
  static Future<bool> hapusMenu(int id) async {
    final response = await http.delete(
      Uri.parse('$baseUrl/menu/$id'),
    );
    return response.statusCode == 200;
  }

  // =====================
  // SISWA
  // =====================

  // READ - Ambil profil siswa
  static Future<SiswaModel> getSiswa(int id) async {
    final response = await http.get(
      Uri.parse('$baseUrl/siswa/$id'),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return SiswaModel.fromJson(data['data']);
    } else {
      throw Exception('Gagal ambil data siswa');
    }
  }

  // UPDATE - Edit profil siswa
  static Future<bool> editSiswa(int id, Map<String, dynamic> data) async {
    final response = await http.put(
      Uri.parse('$baseUrl/siswa/$id'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(data),
    );
    return response.statusCode == 200;
  }

  // =====================
  // PESANAN
  // =====================

  // READ - Ambil semua pesanan siswa
  static Future<List<PesananModel>> getPesanan(int siswaId) async {
    final response = await http.get(
      Uri.parse('$baseUrl/pesanan/siswa/$siswaId'),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      List list = data['data'];
      return list.map((e) => PesananModel.fromJson(e)).toList();
    } else {
      throw Exception('Gagal ambil pesanan');
    }
  }

  // CREATE - Buat pesanan baru (checkout)
  static Future<bool> checkout(int siswaId, String catatan, List items) async {
    final response = await http.post(
      Uri.parse('$baseUrl/pesanan'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'siswa_id': siswaId,
        'catatan': catatan,
        'items': items,
      }),
    );
    return response.statusCode == 201;
  }

  // DELETE - Hapus pesanan
  static Future<bool> hapusPesanan(int id) async {
    final response = await http.delete(
      Uri.parse('$baseUrl/pesanan/$id'),
    );
    return response.statusCode == 200;
  }
}