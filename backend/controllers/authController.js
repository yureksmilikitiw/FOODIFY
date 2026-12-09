const pool = require("../config/database");
const bcrypt = require("bcryptjs");
const jwt = require("jsonwebtoken");

async function daftar(req, res) {
  try {
    const { nama, email, kata_sandi } = req.body;
    if (!nama || !email || !kata_sandi || kata_sandi.length < 6) {
      return res.status(400).json({ berhasil: false, pesan: "Nama, email, dan kata sandi minimal 6 karakter wajib diisi" });
    }
    const [ada] = await pool.query("SELECT id FROM users WHERE email = ?", [email]);
    if (ada.length) return res.status(409).json({ berhasil: false, pesan: "Email sudah terdaftar" });
    const hash = await bcrypt.hash(kata_sandi, 10);
    const [hasil] = await pool.query(
      "INSERT INTO users (nama, email, kata_sandi, peran) VALUES (?, ?, ?, 'pelanggan')",
      [nama, email, hash]
    );
    const [pengguna] = await pool.query("SELECT id, nama, email, peran FROM users WHERE id = ?", [hasil.insertId]);
    res.status(201).json({ berhasil: true, pesan: "Pendaftaran berhasil", data: pengguna[0] });
  } catch (error) {
    console.error("Daftar:", error);
    res.status(500).json({ berhasil: false, pesan: "Gagal mendaftar" });
  }
}

async function masuk(req, res) {
  try {
    const { email, kata_sandi } = req.body;
    if (!email || !kata_sandi) return res.status(400).json({ berhasil: false, pesan: "Email dan kata sandi wajib diisi" });
    const [hasil] = await pool.query("SELECT * FROM users WHERE email = ?", [email]);
    if (!hasil.length) return res.status(401).json({ berhasil: false, pesan: "Email atau kata sandi salah" });
    const pengguna = hasil[0];
    const cocok = await bcrypt.compare(kata_sandi, pengguna.kata_sandi);
    if (!cocok) return res.status(401).json({ berhasil: false, pesan: "Email atau kata sandi salah" });
    const token = jwt.sign(
      { id: pengguna.id, nama: pengguna.nama, email: pengguna.email, peran: pengguna.peran },
      process.env.JWT_SECRET,
      { expiresIn: "1d" }
    );
    res.json({ berhasil: true, pesan: "Login berhasil", token, pengguna: { id: pengguna.id, nama: pengguna.nama, email: pengguna.email, peran: pengguna.peran } });
  } catch (error) {
    console.error("Login:", error);
    res.status(500).json({ berhasil: false, pesan: "Gagal login" });
  }
}

module.exports = { daftar, masuk };
