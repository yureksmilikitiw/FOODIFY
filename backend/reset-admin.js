
require("dotenv").config();

const pool = require("./config/database");
const bcrypt = require("bcryptjs");

async function resetAdmin() {
  try {
    const password = "Foodify123";
    const hash = await bcrypt.hash(password, 10);

    const [hasil] = await pool.query(
      `UPDATE users
       SET kata_sandi = ?, peran = 'admin'
       WHERE email = ?`,
      [hash, "yurek@gmail.com"]
    );

    if (hasil.affectedRows === 0) {
      console.log("Email tidak ditemukan!");
    } else {
      console.log("Password berhasil direset!");
      console.log("Email: yurek@gmail.com");
      console.log("Password: Foodify123");
      console.log("Role: admin");
    }
  } catch (error) {
    console.log("Error:", error.message);
  } finally {
    await pool.end();
  }
}

resetAdmin();
