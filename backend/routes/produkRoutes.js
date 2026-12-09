const express = require("express");
const router = express.Router();
const {
  daftarProduk,
  detailProduk,
  tambahProduk,
  ubahProduk,
  hapusProduk
} = require("../controllers/produkController");
const { autentikasi, khususPeran } = require("../middleware/auth");
const upload = require("../middleware/upload");

router.get("/", daftarProduk);
router.get("/:id", detailProduk);
router.post("/", autentikasi, khususPeran("admin"), upload.single("gambar"), tambahProduk);
router.put("/:id", autentikasi, khususPeran("admin"), upload.single("gambar"), ubahProduk);
router.delete("/:id", autentikasi, khususPeran("admin"), hapusProduk);

module.exports = router;
