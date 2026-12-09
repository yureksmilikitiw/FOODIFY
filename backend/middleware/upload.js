const multer = require("multer");
const path = require("path");
const fs = require("fs");

const folder = path.join(__dirname, "..", "uploads");

if (!fs.existsSync(folder)) {
  fs.mkdirSync(folder, { recursive: true });
}

const penyimpanan = multer.diskStorage({
  destination: (req, file, cb) => cb(null, folder),
  filename: (req, file, cb) => {
    const nama = Date.now() + "-" + Math.round(Math.random() * 1e9);
    cb(null, nama + path.extname(file.originalname).toLowerCase());
  }
});

function filterFile(req, file, cb) {
  const tipe = ["image/jpeg", "image/png", "image/webp"];
  if (!tipe.includes(file.mimetype)) {
    return cb(new Error("Format gambar harus JPG, PNG, atau WEBP"));
  }
  cb(null, true);
}

module.exports = multer({
  storage: penyimpanan,
  fileFilter: filterFile,
  limits: { fileSize: 2 * 1024 * 1024 }
});
