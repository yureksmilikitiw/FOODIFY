# FOODIFY - Flutter + Express + MySQL XAMPP

## 1. Persiapan database XAMPP
1. Buka XAMPP Control Panel.
2. Klik **Start** pada Apache dan MySQL.
3. Buka `http://localhost/phpmyadmin`.
4. Pilih menu **Import**.
5. Pilih file `database/tabel_foodify.sql`, lalu klik **Import/Go**.
6. Database `foodify` dan tabel-tabelnya akan dibuat otomatis.

## 2. Menjalankan backend
Buka terminal di folder `FOODIFY/backend`, lalu jalankan:

```bash
npm install
```

Salin `.env.example` menjadi `.env`. Pengaturan default XAMPP biasanya:

```env
PORT=3000
DB_HOST=localhost
DB_PORT=3306
DB_USER=root
DB_PASSWORD=
DB_NAME=foodify
JWT_SECRET=ganti_dengan_kunci_rahasia_yang_panjang_dan_acak
```

Jika MySQL XAMPP kamu memakai password, isi `DB_PASSWORD` sesuai password tersebut.

Jalankan backend:

```bash
npm start
```

Tes melalui browser: `http://localhost:3000`. Harus muncul pesan REST API FOODIFY berjalan dengan MySQL XAMPP.

## 3. Menjalankan Flutter
Buka terminal di folder `FOODIFY/mobile`:

```bash
flutter pub get
flutter run
```

Alamat API di `mobile/lib/main.dart` sudah otomatis menyesuaikan: Flutter Web/Chrome memakai `http://localhost:3000`, sedangkan Android Emulator memakai `http://10.0.2.2:3000`. Jika memakai HP fisik, ganti alamat API dengan IPv4 komputer yang satu jaringan Wi-Fi dengan HP, dan pastikan firewall mengizinkan port 3000.

## 4. Membuat akun admin
Daftar akun melalui aplikasi seperti biasa. Lalu buka phpMyAdmin > database `foodify` > tab SQL dan jalankan query berikut, ganti email dengan email akun yang didaftarkan:

```sql
UPDATE users SET peran = 'admin' WHERE email = 'emailkamu@gmail.com';
```

Logout lalu login kembali agar token memuat peran admin.

## 5. Fitur
- Registrasi dan login pelanggan.
- Katalog makanan dan minuman dengan gambar.
- Admin dapat menambah, melihat, mengubah, dan menghapus produk.
- Admin dapat memilih foto dari galeri; file disimpan di `backend/uploads`.
- Pemesanan, pengecekan stok, dan pengelolaan status pesanan.

## Catatan
- Pastikan MySQL di XAMPP aktif sebelum menjalankan backend.
- Folder `backend/uploads` dibuat otomatis saat backend mulai menerima upload.
- Jangan mengunggah file `.env` atau folder `node_modules` ke repository publik.
