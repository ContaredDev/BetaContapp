// src/routes/analysisFinance/analysis.js
const express = require("express");
const router = express.Router();
const multer = require("multer");
const { createAnalysis, getAnalysis } = require("../../controllers/analysisController");

const upload = multer({ dest: "uploads/" });

// Endpoint para crear análisis: se espera el NIT en la URL y un archivo TXT en el campo 'file'
router.post("/create/:nit", upload.single("file"), createAnalysis);

// Endpoint para obtener análisis por NIT
router.get("/get/:nit", getAnalysis);

module.exports = router;
