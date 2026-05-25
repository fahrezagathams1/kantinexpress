// routes/pesanan.js
// Semua endpoint yang berhubungan dengan PESANAN ada di sini

const express = require('express');
const router = express.Router();
const db = require('../config/db');

// =====================
// READ - Ambil semua pesanan milik siswa tertentu
// GET http://localhost:3000/api/pesanan/siswa/1
// =====================
router.get('/siswa/:siswa_id', (req, res) => {
  const { siswa_id } = req.params;

  // JOIN ke detail_pesanan dan menu buat ambil isi pesanannya sekalian
  const sql = `
    SELECT 
      p.id, p.total, p.catatan, p.status, p.created_at,
      GROUP_CONCAT(CONCAT(m.nama, ' x', dp.jumlah) SEPARATOR ', ') AS isi_pesanan
    FROM pesanan p
    LEFT JOIN detail_pesanan dp ON p.id = dp.pesanan_id
    LEFT JOIN menu m ON dp.menu_id = m.id
    WHERE p.siswa_id = ?
    GROUP BY p.id
    ORDER BY p.created_at DESC
  `;
  // GROUP_CONCAT = gabungin isi pesanan jadi 1 string, 
  // contoh: "Nasi Padang x1, Es Teh x2"

  db.query(sql, [siswa_id], (err, results) => {
    if (err) {
      return res.status(500).json({ 
        success: false, 
        message: 'Gagal ambil pesanan' 
      });
    }
    res.json({ success: true, data: results });
  });
});

// =====================
// READ - Ambil detail 1 pesanan
// GET http://localhost:3000/api/pesanan/1
// =====================
router.get('/:id', (req, res) => {
  const { id } = req.params;

  const sql = `
    SELECT 
      p.id, p.total, p.catatan, p.status, p.created_at,
      s.nama AS nama_siswa, s.kelas, s.ruangan,
      dp.jumlah, dp.harga AS harga_saat_pesan,
      m.nama AS nama_menu
    FROM pesanan p
    JOIN siswa s ON p.siswa_id = s.id
    JOIN detail_pesanan dp ON p.id = dp.pesanan_id
    JOIN menu m ON dp.menu_id = m.id
    WHERE p.id = ?
  `;

  db.query(sql, [id], (err, results) => {
    if (err) {
      return res.status(500).json({ 
        success: false, 
        message: 'Gagal ambil detail pesanan' 
      });
    }
    if (results.length === 0) {
      return res.status(404).json({ 
        success: false, 
        message: 'Pesanan tidak ditemukan' 
      });
    }
    res.json({ success: true, data: results });
  });
});

// =====================
// CREATE - Buat pesanan baru (checkout dari keranjang)
// POST http://localhost:3000/api/pesanan
// Body: {
//   "siswa_id": 1,
//   "catatan": "pedas sedang",
//   "items": [
//     { "menu_id": 1, "jumlah": 2, "harga": 18000 },
//     { "menu_id": 7, "jumlah": 1, "harga": 5000 }
//   ]
// }
// =====================
router.post('/', (req, res) => {
  const { siswa_id, catatan, items } = req.body;

  if (!siswa_id || !items || items.length === 0) {
    return res.status(400).json({ 
      success: false, 
      message: 'siswa_id dan items wajib diisi' 
    });
  }

  // Hitung total dari items
  const total = items.reduce((sum, item) => sum + (item.harga * item.jumlah), 0);

  // Pakai transaction supaya kalau gagal di tengah, semua dibatalkan
  db.beginTransaction((err) => {
    if (err) return res.status(500).json({ success: false, message: 'Transaction error' });

    // Step 1: Insert ke tabel pesanan dulu
    const sqlPesanan = 'INSERT INTO pesanan (siswa_id, total, catatan) VALUES (?, ?, ?)';
    db.query(sqlPesanan, [siswa_id, total, catatan], (err, result) => {
      if (err) {
        return db.rollback(() => {
          res.status(500).json({ success: false, message: 'Gagal buat pesanan' });
        });
      }

      const pesanan_id = result.insertId; // ambil id pesanan yang baru dibuat

      // Step 2: Insert semua item ke detail_pesanan
      const sqlDetail = 'INSERT INTO detail_pesanan (pesanan_id, menu_id, jumlah, harga) VALUES ?';
      const detailValues = items.map(item => [pesanan_id, item.menu_id, item.jumlah, item.harga]);

      db.query(sqlDetail, [detailValues], (err) => {
        if (err) {
          return db.rollback(() => {
            res.status(500).json({ success: false, message: 'Gagal simpan detail pesanan' });
          });
        }

        // Semua berhasil, commit transaction
        db.commit((err) => {
          if (err) {
            return db.rollback(() => {
              res.status(500).json({ success: false, message: 'Commit error' });
            });
          }
          res.status(201).json({ 
            success: true, 
            message: 'Pesanan berhasil dibuat!',
            pesanan_id 
          });
        });
      });
    });
  });
});

// =====================
// UPDATE - Update status pesanan
// PUT http://localhost:3000/api/pesanan/1/status
// Body: { "status": "selesai" }
// =====================
router.put('/:id/status', (req, res) => {
  const { id } = req.params;
  const { status } = req.body;

  const sql = 'UPDATE pesanan SET status = ? WHERE id = ?';

  db.query(sql, [status, id], (err, result) => {
    if (err) {
      return res.status(500).json({ 
        success: false, 
        message: 'Gagal update status' 
      });
    }
    res.json({ 
      success: true, 
      message: `Status pesanan diupdate jadi ${status}` 
    });
  });
});

// =====================
// DELETE - Hapus pesanan
// DELETE http://localhost:3000/api/pesanan/1
// =====================
router.delete('/:id', (req, res) => {
  const { id } = req.params;

  // Hapus detail dulu baru hapus pesanannya (urutan penting karena ada foreign key)
  db.beginTransaction((err) => {
    if (err) return res.status(500).json({ success: false });

    db.query('DELETE FROM detail_pesanan WHERE pesanan_id = ?', [id], (err) => {
      if (err) return db.rollback(() => res.status(500).json({ success: false, message: 'Gagal hapus detail' }));

      db.query('DELETE FROM pesanan WHERE id = ?', [id], (err, result) => {
        if (err) return db.rollback(() => res.status(500).json({ success: false, message: 'Gagal hapus pesanan' }));

        db.commit(() => {
          res.json({ success: true, message: 'Pesanan berhasil dihapus' });
        });
      });
    });
  });
});

module.exports = router;
