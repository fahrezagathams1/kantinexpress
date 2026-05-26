// server.js
// Ini file UTAMA backend — yang pertama dijalankan
// Tugasnya: nyalain server dan daftarkan semua routes

const express = require('express');
const cors = require('cors');
const app = express();

// =====================
// MIDDLEWARE
// Middleware = sesuatu yang dijalankan sebelum request sampai ke route
// =====================

// cors() — izinkan Flutter (beda port) bisa akses API ini
// Tanpa ini Flutter bakal ditolak karena beda origin
app.use(cors());

// express.json() — supaya bisa baca body request yang formatnya JSON
app.use(express.json());

// =====================
// ROUTES
// Daftarkan semua route di sini
// Semua endpoint menu dimulai dengan /api/menu
// =====================
const menuRoutes = require('./routes/menu');
const pesananRoutes = require('./routes/pesanan');
const siswaRoutes = require('./routes/siswa');

app.use('/api/menu', menuRoutes);       // → routes/menu.js
app.use('/api/pesanan', pesananRoutes); // → routes/pesanan.js
app.use('/api/siswa', siswaRoutes);     // → routes/siswa.js

// =====================
// ROUTE DEFAULT
// Buat ngecek apakah server jalan
// GET http://localhost:3000
// =====================
app.get('/', (req, res) => {
  res.json({ 
    message: '🍽️ KantinExpress API berjalan!',
    endpoints: {
      menu: '/api/menu',
      pesanan: '/api/pesanan',
      siswa: '/api/siswa'
    }
  });
});

// =====================
// JALANKAN SERVER
// Port 3000 = alamat localhost:3000
// =====================
const PORT = 3000;
app.listen(PORT, () => {
  console.log(`🚀 Server jalan di http://localhost:${PORT}`);
  console.log(`📋 Endpoints tersedia:`);
  console.log(`   GET  http://localhost:${PORT}/api/menu`);
  console.log(`   GET  http://localhost:${PORT}/api/pesanan/siswa/:id`);
  console.log(`   GET  http://localhost:${PORT}/api/siswa/:id`);
});
