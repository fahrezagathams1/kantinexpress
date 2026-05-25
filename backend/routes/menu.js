// routes/menu.js
// Semua endpoint yang berhubungan dengan MENU ada di sini
// CREATE, READ, UPDATE, DELETE menu

const express = require('express');
const router = express.Router();
const db = require('../config/db'); // import koneksi database

// =====================
// READ - Ambil semua menu
// GET http://localhost:3000/api/menu
// =====================
router.get('/', (req, res) => {
  const sql = 'SELECT * FROM menu ORDER BY kategori, nama';
  
  db.query(sql, (err, results) => {
    if (err) {
      return res.status(500).json({ 
        success: false, 
        message: 'Gagal ambil data menu' 
      });
    }
    res.json({ 
      success: true, 
      data: results 
    });
  });
});

// =====================
// READ - Ambil menu berdasarkan kategori
// GET http://localhost:3000/api/menu/kategori/berat
// =====================
router.get('/kategori/:kategori', (req, res) => {
  const { kategori } = req.params; // ambil kategori dari URL
  const sql = 'SELECT * FROM menu WHERE kategori = ? AND tersedia = true';
  
  db.query(sql, [kategori], (err, results) => {
    if (err) {
      return res.status(500).json({ 
        success: false, 
        message: 'Gagal ambil data menu' 
      });
    }
    res.json({ 
      success: true, 
      data: results 
    });
  });
});

// =====================
// CREATE - Tambah menu baru
// POST http://localhost:3000/api/menu
// Body: { "nama": "Nasi Padang", "harga": 18000, "kategori": "berat" }
// =====================
router.post('/', (req, res) => {
  const { nama, harga, kategori } = req.body; // ambil data dari body request

  // validasi — pastikan semua field terisi
  if (!nama || !harga || !kategori) {
    return res.status(400).json({ 
      success: false, 
      message: 'Nama, harga, dan kategori wajib diisi' 
    });
  }

  const sql = 'INSERT INTO menu (nama, harga, kategori) VALUES (?, ?, ?)';
  
  db.query(sql, [nama, harga, kategori], (err, result) => {
    if (err) {
      return res.status(500).json({ 
        success: false, 
        message: 'Gagal tambah menu' 
      });
    }
    res.status(201).json({ 
      success: true, 
      message: 'Menu berhasil ditambah',
      id: result.insertId // kembalikan id menu yang baru dibuat
    });
  });
});

// =====================
// UPDATE - Edit menu
// PUT http://localhost:3000/api/menu/1
// Body: { "harga": 20000 }
// =====================
router.put('/:id', (req, res) => {
  const { id } = req.params;
  const { nama, harga, kategori, tersedia } = req.body;

  const sql = `
    UPDATE menu 
    SET nama = COALESCE(?, nama), 
        harga = COALESCE(?, harga), 
        kategori = COALESCE(?, kategori),
        tersedia = COALESCE(?, tersedia)
    WHERE id = ?
  `;
  // COALESCE = kalau nilainya null, pakai nilai lama (jadi ga harus kirim semua field)

  db.query(sql, [nama, harga, kategori, tersedia, id], (err, result) => {
    if (err) {
      return res.status(500).json({ 
        success: false, 
        message: 'Gagal update menu' 
      });
    }
    if (result.affectedRows === 0) {
      return res.status(404).json({ 
        success: false, 
        message: 'Menu tidak ditemukan' 
      });
    }
    res.json({ 
      success: true, 
      message: 'Menu berhasil diupdate' 
    });
  });
});

// =====================
// DELETE - Hapus menu
// DELETE http://localhost:3000/api/menu/1
// =====================
router.delete('/:id', (req, res) => {
  const { id } = req.params;
  const sql = 'DELETE FROM menu WHERE id = ?';

  db.query(sql, [id], (err, result) => {
    if (err) {
      return res.status(500).json({ 
        success: false, 
        message: 'Gagal hapus menu' 
      });
    }
    if (result.affectedRows === 0) {
      return res.status(404).json({ 
        success: false, 
        message: 'Menu tidak ditemukan' 
      });
    }
    res.json({ 
      success: true, 
      message: 'Menu berhasil dihapus' 
    });
  });
});

module.exports = router; // export supaya bisa dipakai di server.js
