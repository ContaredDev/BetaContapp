// src/routes/taxDates/TaxDates.js
const express = require("express");
const router = express.Router();
const multer = require("multer");
const { createTaxDates, getTaxDates, getTaxDatesByNit,getRetencion, getIvaBimestral, getIvaCuatrimestral, getNaturales, getJuridicas, getRub, getRstBimestral, getRstAnual } = require("../../controllers/taxDatesController");

const upload = multer({ dest: "uploads/" });

// Ruta para crear los Tax Dates (procesar Excel e insertar en BD)
router.post("/upload-excel", upload.single("file"), createTaxDates);

// Ruta para obtener los Tax Dates (reconstruir JSON desde la BD)
router.get("/data", getTaxDates);
router.get("/by-nit", getTaxDatesByNit)
router.get("/withholding", getRetencion); // retención en la fuente
router.get("/bimonthly", getIvaBimestral); // iva_bimestral
router.get("/fourmonthly", getIvaCuatrimestral); // iva_cuatrimestral
router.get("/natural", getNaturales); // personas naturales
router.get("/juridical", getJuridicas); // personas jurídicas
router.get("/rub", getRub); // rub
router.get("/rst-bimonthly", getRstBimestral); // rst_bimestral
router.get("/rst-annual", getRstAnual); // rst_anual


module.exports = router;
