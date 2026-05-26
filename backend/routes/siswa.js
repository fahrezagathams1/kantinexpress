// routes/siswa.js
// Semua endpoint yang berhubungan dengan PROFIL SISWA

const express = require('express');
const router = express.Router();
const db = require('../config/db');

// =====================
// READ - Ambil data siswa by id
// GET http://localhost:3000/api/siswa/1
// =====================
router.get('/:id', (req, res) => {
  const { id } = req.params;
  const sql = 'SELECT * FROM siswa WHERE id = ?';

  db.query(sql, [id], (err, results) => {
    if (err) {
      return res.status(500).json({ 
        success: false, 
        message: 'Gagal ambil data siswa' 
      });
    }
    if (results.length === 0) {
      return res.status(404).json({ 
        success: false, 
        message: 'Siswa tidak ditemukan' 
      });
    }
    res.json({ success: true, data: results[0] });
  });
});

// =====================
// CREATE - Daftarkan siswa baru
// POST http://localhost:3000/api/siswa
// Body: { "nama": "Anisa", "kelas": "X IPA 2", "ruangan": "Ruang 14" }
// =====================
router.post('/', (req, res) => {
  const { nama, kelas, ruangan } = req.body;

  if (!nama || !kelas || !ruangan) {
    return res.status(400).json({ 
      success: false, 
      message: 'Nama, kelas, dan ruangan wajib diisi' 
    });
  }

  const sql = 'INSERT INTO siswa (nama, kelas, ruangan) VALUES (?, ?, ?)';

  db.query(sql, [nama, kelas, ruangan], (err, result) => {
    if (err) {
      return res.status(500).json({ 
        success: false, 
        message: 'Gagal daftar siswa' 
      });
    }
    res.status(201).json({ 
      success: true, 
      message: 'Siswa berhasil didaftarkan',
      id: result.insertId 
    });
  });
});

// =====================
// UPDATE - Edit profil siswa
// PUT http://localhost:3000/api/siswa/1
// Body: { "ruangan": "Ruang 15 - Lantai 2" }
// =====================
router.put('/:id', (req, res) => {
  const { id } = req.params;
  const { nama, kelas, ruangan } = req.body;

  const sql = `
    UPDATE siswa 
    SET nama = COALESCE(?, nama),
        kelas = COALESCE(?, kelas),
        ruangan = COALESCE(?, ruangan)
    WHERE id = ?
  `;

  db.query(sql, [nama, kelas, ruangan, id], (err, result) => {
    if (err) {
      return res.status(500).json({ 
        success: false, 
        message: 'Gagal update profil' 
      });
    }
    res.json({ 
      success: true, 
      message: 'Profil berhasil diupdate' 
    });
  });
});

// =====================
// DELETE - Hapus akun siswa
// DELETE http://localhost:3000/api/siswa/1
// =====================
router.delete('/:id', (req, res) => {
  const { id } = req.params;
  const sql = 'DELETE FROM siswa WHERE id = ?';

  db.query(sql, [id], (err, result) => {
    if (err) {
      return res.status(500).json({ 
        success: false, 
        message: 'Gagal hapus siswa' 
      });
    }
    res.json({ 
      success: true, 
      message: 'Akun siswa berhasil dihapus' 
    });
  });
});

module.exports = router;
