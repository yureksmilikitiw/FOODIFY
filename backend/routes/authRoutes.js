const express = require("express");
const router = express.Router();
const { daftar, masuk } = require("../controllers/authController");

router.post("/daftar", daftar);
router.post("/masuk", masuk);

module.exports = router;
