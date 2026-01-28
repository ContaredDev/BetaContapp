const express = require("express");
const router = express.Router();
const multer = require("multer");
const { createVenta, getVenta } = require("../../controllers/saleController");

const upload = multer({ dest: "uploads/" });

router.post("/create/:nit", upload.single("file"), createVenta);
router.get("/get/:nit", getVenta);

module.exports = router;
