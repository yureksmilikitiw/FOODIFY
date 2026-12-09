// Jalankan sekali: node akun_uji.js
const bcrypt = require("bcryptjs");
const pool = require("./config/database");

(async () => {
  const akun = [
    ["Admin Uji", "admin@foodify.test", "admin123", "admin"],
    ["Pelanggan Uji", "pelanggan@foodify.test", "pelanggan123", "pelanggan"]
  ];
  for (const [nama, email, sandi, peran] of akun) {
    await pool.query("INSERT IGNORE INTO users (nama, email, kata_sandi, peran) VALUES (?, ?, ?, ?)",
      [nama, email, await bcrypt.hash(sandi, 10), peran]);
  }
  console.log("Akun uji siap");
  await pool.end();
})().catch(e => { console.error(e.message); process.exit(1); });
