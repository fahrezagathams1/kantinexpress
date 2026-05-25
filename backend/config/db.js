// config/db.js
// File ini khusus buat koneksi ke MySQL
// Semua file lain tinggal import file ini

const mysql = require('mysql2');

// Ganti sesuai settingan MySQL kamu
const db = mysql.createConnection({
  host: 'localhost',      // alamat MySQL, localhost karena local
  user: 'root',           // username MySQL kamu
  password: 'rahasia',           // password MySQL kamu (kosong kalau pakai XAMPP default)
  database: 'kantinexpress' // nama database yang kita buat
});

// Coba konek ke MySQL
db.connect((err) => {
  if (err) {
    console.log('❌ Gagal konek ke MySQL:', err.message);
    return;
  }
  console.log('✅ Berhasil konek ke MySQL!');
});

// Export supaya bisa dipakai di file lain
module.exports = db;
