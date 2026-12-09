const pool = require("../config/database");

async function daftarProduk(req, res) {
  try {
    const [data] = await pool.query(`SELECT p.*, k.nama AS nama_kategori FROM produk p JOIN kategori k ON k.id = p.kategori_id ORDER BY p.id DESC`);
    res.json({ berhasil: true, data });
  } catch (error) {
    console.error("Daftar produk:", error);
    res.status(500).json({ berhasil: false, pesan: "Gagal mengambil produk" });
  }
}

async function detailProduk(req, res) {
  try {
    const [data] = await pool.query(`SELECT p.*, k.nama AS nama_kategori FROM produk p JOIN kategori k ON k.id = p.kategori_id WHERE p.id = ?`, [req.params.id]);
    if (!data.length) return res.status(404).json({ berhasil: false, pesan: "Produk tidak ditemukan" });
    res.json({ berhasil: true, data: data[0] });
  } catch (error) {
    console.error("Detail produk:", error);
    res.status(500).json({ berhasil: false, pesan: "Gagal mengambil detail produk" });
  }
}

async function tambahProduk(req, res) {
  try {
    const { nama, deskripsi, harga, stok, kategori_id } = req.body;
    if (!nama || harga === undefined || stok === undefined || !kategori_id || Number(harga) < 0 || Number(stok) < 0 || !Number.isFinite(Number(harga)) || !Number.isInteger(Number(stok))) {
      return res.status(400).json({ berhasil: false, pesan: "Nama, harga, stok, dan kategori wajib diisi" });
    }
    const gambar = req.file ? `/uploads/${req.file.filename}` : null;
    const [hasil] = await pool.query(
      `INSERT INTO produk (nama, deskripsi, harga, stok, kategori_id, gambar) VALUES (?, ?, ?, ?, ?, ?)`,
      [nama, deskripsi || "", Number(harga), Number(stok), Number(kategori_id), gambar]
    );
    const [data] = await pool.query("SELECT * FROM produk WHERE id = ?", [hasil.insertId]);
    res.status(201).json({ berhasil: true, pesan: "Produk berhasil ditambahkan", data: data[0] });
  } catch (error) {
    console.error("Tambah produk:", error);
    res.status(500).json({ berhasil: false, pesan: "Gagal menambahkan produk" });
  }
}

async function ubahProduk(req, res) {
  try {
    const { nama, deskripsi, harga, stok, kategori_id } = req.body;
    const [lama] = await pool.query("SELECT * FROM produk WHERE id = ?", [req.params.id]);
    if (!lama.length) return res.status(404).json({ berhasil: false, pesan: "Produk tidak ditemukan" });
    const item = lama[0];
    const gambar = req.file ? `/uploads/${req.file.filename}` : item.gambar;
    await pool.query(
      `UPDATE produk SET nama = ?, deskripsi = ?, harga = ?, stok = ?, kategori_id = ?, gambar = ? WHERE id = ?`,
      [nama ?? item.nama, deskripsi ?? item.deskripsi, harga === undefined ? item.harga : Number(harga), stok === undefined ? item.stok : Number(stok), kategori_id === undefined ? item.kategori_id : Number(kategori_id), gambar, req.params.id]
    );
    const [data] = await pool.query("SELECT * FROM produk WHERE id = ?", [req.params.id]);
    res.json({ berhasil: true, pesan: "Produk berhasil diubah", data: data[0] });
  } catch (error) {
    console.error("Ubah produk:", error);
    res.status(500).json({ berhasil: false, pesan: "Gagal mengubah produk" });
  }
}

async function hapusProduk(req, res) {
  try {
    const [hasil] = await pool.query("DELETE FROM produk WHERE id = ?", [req.params.id]);
    if (!hasil.affectedRows) return res.status(404).json({ berhasil: false, pesan: "Produk tidak ditemukan" });
    res.json({ berhasil: true, pesan: "Produk berhasil dihapus" });
  } catch (error) {
    console.error("Hapus produk:", error);
    res.status(500).json({ berhasil: false, pesan: "Gagal menghapus produk. Periksa apakah produk sudah dipesan." });
  }
}

module.exports = { daftarProduk, detailProduk, tambahProduk, ubahProduk, hapusProduk };
