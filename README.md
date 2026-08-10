# Web UMKM Distrik Prafi — Full Stack

Project siap jalan yang menggabungkan:

- Frontend HTML/CSS/JavaScript
- Backend Node.js + Express
- MySQL 8
- JWT authentication
- Role `admin` dan `penjual`
- CRUD UMKM
- CRUD Produk
- Kategori
- Dashboard Admin
- Verifikasi UMKM
- Dashboard Penjual
- Marketplace penjual
- Detail lokasi/distrik

## Opsi tercepat: Docker

Pastikan Docker Desktop aktif, lalu di folder project jalankan:

```bash
docker compose up --build
```

Buka:

```text
http://localhost:3000
```

Database MySQL berjalan otomatis di container dan disimpan pada volume `mysql_data`.

## Akun demo

Admin:

```text
Email    : admin@prafi.test
Password : admin12345
```

Penjual:

```text
Email    : penjual@prafi.test
Password : penjual12345
```

## Tanpa Docker / XAMPP

1. Pastikan MySQL aktif.
2. Buat database `db_umkm` atau jalankan:

```bash
mysql -u root -p < db/schema.sql
```

3. Salin `.env.example` menjadi `.env` dan sesuaikan password MySQL.
4. Jalankan:

```bash
npm install
npm run setup-db
npm start
```

5. Buka `http://localhost:3000`.

## API utama

```text
GET  /api/health
POST /api/auth/login
POST /api/auth/register
GET  /api/auth/me

GET  /api/public/umkm
GET  /api/public/umkm/:id
GET  /api/public/produk
GET  /api/public/kategori
GET  /api/public/distrik

GET/POST/PUT/DELETE /api/umkm
GET/POST/PUT/DELETE /api/produk

GET /api/admin/dashboard
PUT /api/admin/umkm/:id/status
GET/POST/DELETE /api/admin/kategori
GET/POST /api/admin/pengumuman
GET /api/admin/aktivitas-log
```

## Catatan

Versi ini menggunakan frontend yang langsung disajikan oleh Express, sehingga tidak perlu menjalankan server frontend terpisah. Untuk deployment produksi, ubah `JWT_SECRET`, password database, dan kredensial demo.
