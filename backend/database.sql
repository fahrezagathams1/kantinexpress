-- Jalankan SQL ini di phpMyAdmin atau MySQL Workbench dulu
-- sebelum menjalankan Node.js

-- 1. Buat database
CREATE DATABASE IF NOT EXISTS kantinexpress;
USE kantinexpress;

-- 2. Tabel siswa (profil pengguna)
CREATE TABLE siswa (
  id INT AUTO_INCREMENT PRIMARY KEY,
  nama VARCHAR(100) NOT NULL,
  kelas VARCHAR(20) NOT NULL,
  ruangan VARCHAR(50) NOT NULL,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- 3. Tabel menu (daftar makanan/minuman)
CREATE TABLE menu (
  id INT AUTO_INCREMENT PRIMARY KEY,
  nama VARCHAR(100) NOT NULL,
  harga INT NOT NULL,
  -- kategori: 'berat', 'ringan', 'minuman'
  kategori ENUM('berat', 'ringan', 'minuman') NOT NULL,
  tersedia BOOLEAN DEFAULT TRUE,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- 4. Tabel pesanan (header pesanan)
CREATE TABLE pesanan (
  id INT AUTO_INCREMENT PRIMARY KEY,
  siswa_id INT NOT NULL,
  total INT NOT NULL,
  catatan TEXT,
  -- status pesanan
  status ENUM('diproses', 'selesai', 'dibatalkan') DEFAULT 'diproses',
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (siswa_id) REFERENCES siswa(id)
);

-- 5. Tabel detail pesanan (isi tiap pesanan)
CREATE TABLE detail_pesanan (
  id INT AUTO_INCREMENT PRIMARY KEY,
  pesanan_id INT NOT NULL,
  menu_id INT NOT NULL,
  jumlah INT NOT NULL,
  harga INT NOT NULL,  -- harga saat dipesan (disimpan biar ga berubah)
  FOREIGN KEY (pesanan_id) REFERENCES pesanan(id),
  FOREIGN KEY (menu_id) REFERENCES menu(id)
);

-- 6. Dummy data siswa
INSERT INTO siswa (nama, kelas, ruangan) VALUES
('Anisa Rahmawati', 'X IPA 2', 'Ruang 14 - Lantai 2'),
('Budi Santoso', 'XI IPS 1', 'Ruang 8 - Lantai 1');

-- 7. Dummy data menu
INSERT INTO menu (nama, harga, kategori) VALUES
('Paket Nasi Padang', 18000, 'berat'),
('Paket Nasi Uduk', 15000, 'berat'),
('Paket Nasi Goreng', 12000, 'berat'),
('Paket Mie Ayam', 10000, 'berat'),
('Gorengan', 2000, 'ringan'),
('Risoles', 3000, 'ringan'),
('Es Teh Manis', 5000, 'minuman'),
('Es Jeruk', 6000, 'minuman'),
('Air Mineral', 3000, 'minuman');
