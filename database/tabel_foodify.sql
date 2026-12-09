CREATE DATABASE IF NOT EXISTS foodify CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE foodify;

CREATE TABLE IF NOT EXISTS users (
  id INT AUTO_INCREMENT PRIMARY KEY,
  nama VARCHAR(100) NOT NULL,
  email VARCHAR(120) NOT NULL UNIQUE,
  kata_sandi VARCHAR(255) NOT NULL,
  peran ENUM('admin','pelanggan') NOT NULL DEFAULT 'pelanggan',
  dibuat_pada TIMESTAMP DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS kategori (
  id INT AUTO_INCREMENT PRIMARY KEY,
  nama VARCHAR(50) NOT NULL UNIQUE
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS produk (
  id INT AUTO_INCREMENT PRIMARY KEY,
  nama VARCHAR(120) NOT NULL,
  deskripsi TEXT,
  harga DECIMAL(12,2) NOT NULL,
  stok INT NOT NULL DEFAULT 0,
  kategori_id INT NOT NULL,
  gambar VARCHAR(500),
  dibuat_pada TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT fk_produk_kategori FOREIGN KEY (kategori_id) REFERENCES kategori(id)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS pesanan (
  id INT AUTO_INCREMENT PRIMARY KEY,
  user_id INT NOT NULL,
  total_harga DECIMAL(12,2) NOT NULL,
  alamat TEXT NOT NULL,
  status ENUM('menunggu','diproses','selesai','dibatalkan') NOT NULL DEFAULT 'menunggu',
  dibuat_pada TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT fk_pesanan_user FOREIGN KEY (user_id) REFERENCES users(id)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS detail_pesanan (
  id INT AUTO_INCREMENT PRIMARY KEY,
  pesanan_id INT NOT NULL,
  produk_id INT NOT NULL,
  jumlah INT NOT NULL,
  harga_satuan DECIMAL(12,2) NOT NULL,
  CONSTRAINT fk_detail_pesanan FOREIGN KEY (pesanan_id) REFERENCES pesanan(id) ON DELETE CASCADE,
  CONSTRAINT fk_detail_produk FOREIGN KEY (produk_id) REFERENCES produk(id)
) ENGINE=InnoDB;

INSERT IGNORE INTO kategori (id, nama) VALUES (1, 'Makanan'), (2, 'Minuman');

INSERT INTO produk (nama, deskripsi, harga, stok, kategori_id, gambar) VALUES
('Nasi Goreng Spesial', 'Nasi goreng dengan telur dan ayam', 18000, 25, 1, 'https://images.unsplash.com/photo-1603133872878-684f208fb84b?w=700'),
('Ayam Geprek', 'Ayam renyah dengan sambal pilihan', 20000, 20, 1, 'https://images.unsplash.com/photo-1626082927389-6cd097cdc6ec?w=700'),
('Bakso Kuah', 'Bakso sapi dengan kuah hangat', 15000, 30, 1, 'https://images.unsplash.com/photo-1569562211093-4ed0d0758f4f?w=700'),
('Mie Goreng', 'Mie goreng dengan sayuran', 16000, 25, 1, 'https://images.unsplash.com/photo-1569718212165-3a8278d5f624?w=700'),
('Sate Ayam', 'Sate ayam dengan bumbu kacang', 22000, 18, 1, 'https://images.unsplash.com/photo-1529042410759-befb1204b468?w=700'),
('Martabak Telur', 'Martabak telur gurih', 17000, 15, 1, 'https://images.unsplash.com/photo-1604908176997-125f25cc6f3d?w=700'),
('Es Teh Manis', 'Teh manis dingin', 5000, 50, 2, 'https://images.unsplash.com/photo-1556679343-c7306c1976bc?w=700'),
('Jus Jeruk', 'Jus jeruk segar', 10000, 25, 2, 'https://images.unsplash.com/photo-1600271886742-f049cd451bba?w=700'),
('Es Cokelat', 'Minuman cokelat dingin', 12000, 20, 2, 'https://images.unsplash.com/photo-1542990253-0b8be2a4c6a1?w=700'),
('Jus Alpukat', 'Jus alpukat segar', 13000, 20, 2, 'https://images.unsplash.com/photo-1525385133512-2f3bdd039054?w=700'),
('Kopi Susu', 'Kopi susu dingin', 12000, 30, 2, 'https://images.unsplash.com/photo-1461023058943-07fcbe16d735?w=700'),
('Jus Mangga', 'Jus mangga segar', 11000, 20, 2, 'https://images.unsplash.com/photo-1600271886742-f049cd451bba?w=700');
