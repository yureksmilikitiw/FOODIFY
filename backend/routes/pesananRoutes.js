const express = require("express");
const router = express.Router();
const { buatPesanan, daftarPesanan, ubahStatus } = require("../controllers/pesananController");
const { autentikasi, khususPeran } = require("../middleware/auth");

router.post("/", autentikasi, khususPeran("pelanggan"), buatPesanan);
router.get("/", autentikasi, daftarPesanan);
router.patch("/:id/status", autentikasi, khususPeran("admin"), ubahStatus);

module.exports = router;
