require("dotenv").config();
const express = require("express");
const cors = require("cors");
const path = require("path");
const pool = require("./config/database");
const authRoutes = require("./routes/authRoutes");
const produkRoutes = require("./routes/produkRoutes");
const pesananRoutes = require("./routes/pesananRoutes");

const app = express();
app.use(cors());
app.use(express.json());
app.use(express.urlencoded({ extended: true }));
app.use("/uploads", express.static(path.join(__dirname, "uploads")));

app.get("/", (req, res) => res.json({ berhasil: true, pesan: "REST API FOODIFY berjalan dengan MySQL XAMPP", endpoint: ["/api/auth", "/api/produk", "/api/pesanan"] }));
app.use("/api/auth", authRoutes);
app.use("/api/produk", produkRoutes);
app.use("/api/pesanan", pesananRoutes);
app.use((req, res) => res.status(404).json({ berhasil: false, pesan: "Endpoint tidak ditemukan" }));
app.use((error, req, res, next) => res.status(400).json({ berhasil: false, pesan: error.message || "Terjadi kesalahan" }));

const port = process.env.PORT || 3000;
pool.query("SELECT 1")
  .then(() => app.listen(port, "0.0.0.0", () => console.log(`Server FOODIFY berjalan pada port ${port}`)))
  .catch(error => { console.error("Koneksi database MySQL gagal:", error.message); process.exit(1); });
