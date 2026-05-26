# KantinExpress - Backend API

## Cara Menjalankan

### 1. Setup Database
- Buka phpMyAdmin (http://localhost/phpmyadmin)
- Klik "New" → buat database bernama `kantinexpress`
- Klik tab "SQL" → copy paste isi file `database.sql` → klik Go

### 2. Install Dependencies
```bash
cd backend
npm install
```

### 3. Jalankan Server
```bash
node server.js
```
atau pakai nodemon (auto-restart kalau ada perubahan):
```bash
npx nodemon server.js
```

### 4. Test di Postman

#### MENU
| Method | URL | Keterangan |
|--------|-----|------------|
| GET | http://localhost:3000/api/menu | Ambil semua menu |
| GET | http://localhost:3000/api/menu/kategori/berat | Menu kategori berat |
| GET | http://localhost:3000/api/menu/kategori/ringan | Menu kategori ringan |
| GET | http://localhost:3000/api/menu/kategori/minuman | Menu kategori minuman |
| POST | http://localhost:3000/api/menu | Tambah menu baru |
| PUT | http://localhost:3000/api/menu/1 | Edit menu |
| DELETE | http://localhost:3000/api/menu/1 | Hapus menu |

#### PESANAN
| Method | URL | Keterangan |
|--------|-----|------------|
| GET | http://localhost:3000/api/pesanan/siswa/1 | Pesanan milik siswa id 1 |
| GET | http://localhost:3000/api/pesanan/1 | Detail pesanan id 1 |
| POST | http://localhost:3000/api/pesanan | Buat pesanan baru |
| PUT | http://localhost:3000/api/pesanan/1/status | Update status pesanan |
| DELETE | http://localhost:3000/api/pesanan/1 | Hapus pesanan |

#### SISWA
| Method | URL | Keterangan |
|--------|-----|------------|
| GET | http://localhost:3000/api/siswa/1 | Profil siswa id 1 |
| POST | http://localhost:3000/api/siswa | Daftar siswa baru |
| PUT | http://localhost:3000/api/siswa/1 | Edit profil siswa |
| DELETE | http://localhost:3000/api/siswa/1 | Hapus akun siswa |

### Contoh Body POST Pesanan (di Postman)
```json
{
  "siswa_id": 1,
  "catatan": "pedas sedang",
  "items": [
    { "menu_id": 1, "jumlah": 1, "harga": 18000 },
    { "menu_id": 7, "jumlah": 2, "harga": 5000 }
  ]
}
```
