const pool = require("../config/database");

async function buatPesanan(req, res) {
  let koneksi;
  try {
    const { produk_id, jumlah, alamat } = req.body;
    const banyak = Number(jumlah);
    if (!produk_id || !Number.isInteger(banyak) || banyak < 1 || !alamat) {
      return res.status(400).json({ berhasil: false, pesan: "Produk, jumlah minimal 1, dan alamat wajib diisi" });
    }
    koneksi = await pool.getConnection();
    await koneksi.beginTransaction();
    const [produk] = await koneksi.query("SELECT * FROM produk WHERE id = ? FOR UPDATE", [produk_id]);
    if (!produk.length) {
      await koneksi.rollback();
      return res.status(404).json({ berhasil: false, pesan: "Produk tidak ditemukan" });
    }
    const item = produk[0];
    if (item.stok < banyak) {
      await koneksi.rollback();
      return res.status(400).json({ berhasil: false, pesan: "Stok produk tidak mencukupi" });
    }
    const total = Number(item.harga) * banyak;
    const [pesanan] = await koneksi.query(
      "INSERT INTO pesanan (user_id, total_harga, alamat, status) VALUES (?, ?, ?, 'menunggu')",
      [req.pengguna.id, total, alamat]
    );
    await koneksi.query(
      "INSERT INTO detail_pesanan (pesanan_id, produk_id, jumlah, harga_satuan) VALUES (?, ?, ?, ?)",
      [pesanan.insertId, item.id, banyak, item.harga]
    );
    await koneksi.query("UPDATE produk SET stok = stok - ? WHERE id = ?", [banyak, item.id]);
    await koneksi.commit();
    const [data] = await pool.query("SELECT * FROM pesanan WHERE id = ?", [pesanan.insertId]);
    res.status(201).json({ berhasil: true, pesan: "Pesanan berhasil dibuat", data: data[0] });
  } catch (error) {
    if (koneksi) await koneksi.rollback();
    console.error("Buat pesanan:", error);
    res.status(500).json({ berhasil: false, pesan: "Gagal membuat pesanan" });
  } finally {
    if (koneksi) koneksi.release();
  }
}

async function daftarPesanan(req, res) {
  try {
    let sql;
    let parameter = [];
    if (req.pengguna.peran === "admin") {
      sql = `SELECT ps.*, u.nama AS nama_pelanggan, GROUP_CONCAT(CONCAT(pr.nama, ' (', dp.jumlah, ')') SEPARATOR ', ') AS daftar_produk FROM pesanan ps JOIN users u ON u.id = ps.user_id JOIN detail_pesanan dp ON dp.pesanan_id = ps.id JOIN produk pr ON pr.id = dp.produk_id GROUP BY ps.id, u.nama ORDER BY ps.id DESC`;
    } else {
      sql = `SELECT ps.*, GROUP_CONCAT(CONCAT(pr.nama, ' (', dp.jumlah, ')') SEPARATOR ', ') AS daftar_produk FROM pesanan ps JOIN detail_pesanan dp ON dp.pesanan_id = ps.id JOIN produk pr ON pr.id = dp.produk_id WHERE ps.user_id = ? GROUP BY ps.id ORDER BY ps.id DESC`;
      parameter = [req.pengguna.id];
    }
    const [data] = await pool.query(sql, parameter);
    res.json({ berhasil: true, data });
  } catch (error) {
    console.error("Daftar pesanan:", error);
    res.status(500).json({ berhasil: false, pesan: "Gagal mengambil pesanan" });
  }
}

async function ubahStatus(req, res) {
  try {
    const { status } = req.body;
    const pilihan = ["menunggu", "diproses", "selesai", "dibatalkan"];
    if (!pilihan.includes(status)) return res.status(400).json({ berhasil: false, pesan: "Status pesanan tidak valid" });
    const [hasil] = await pool.query("UPDATE pesanan SET status = ? WHERE id = ?", [status, req.params.id]);
    if (!hasil.affectedRows) return res.status(404).json({ berhasil: false, pesan: "Pesanan tidak ditemukan" });
    const [data] = await pool.query("SELECT * FROM pesanan WHERE id = ?", [req.params.id]);
    res.json({ berhasil: true, pesan: "Status pesanan berhasil diubah", data: data[0] });
  } catch (error) {
    console.error("Ubah status:", error);
    res.status(500).json({ berhasil: false, pesan: "Gagal mengubah status pesanan" });
  }
}

module.exports = { buatPesanan, daftarPesanan, ubahStatus };
