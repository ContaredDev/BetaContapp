const express = require("express");
const router = express.Router();

// Importar todas las rutas
router.use("/auth", require("./auth")); // Rutas de autenticación
router.use("/user", require("./users/user")); // Rutas de usuario
router.use("/company", require("./companies/company")); // Rutas de compañías
router.use("/representative", require("./representatives/representative")); // Rutas de compañías
router.use("/payment", require("./payment/payment")); // Rutas de recibos
router.use("/tax", require("./taxDates/taxDates")); // Rutas de recibos
router.use("/analysis", require("./analysis/analysis")); // Rutas de análisis
router.use("/sale", require("./sale/sale")); // Rutas de ventas
router.use("/fiscal", require("./fiscalResponsability/fiscalResponsability")); // Rutas de análisis

module.exports = router;
