const jwt = require("jsonwebtoken");

function autentikasi(req, res, next) {
  const header = req.headers.authorization;

  if (!header || !header.startsWith("Bearer ")) {
    return res.status(401).json({
      berhasil: false,
      pesan: "Token tidak ditemukan"
    });
  }

  try {
    const token = header.split(" ")[1];
    req.pengguna = jwt.verify(token, process.env.JWT_SECRET);
    next();
  } catch (error) {
    return res.status(401).json({
      berhasil: false,
      pesan: "Token tidak valid atau sudah kedaluwarsa"
    });
  }
}

function khususPeran(...peran) {
  return (req, res, next) => {
    if (!req.pengguna || !peran.includes(req.pengguna.peran)) {
      return res.status(403).json({
        berhasil: false,
        pesan: "Anda tidak memiliki hak akses"
      });
    }
    next();
  };
}

module.exports = { autentikasi, khususPeran };
