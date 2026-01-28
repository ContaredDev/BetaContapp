const express = require("express");
const {
  getAllPayments,
  getPaymentsByNit,
  createPayment,
  updatePayment,
  deletePayment
} = require("../../controllers/paymentController");
const { check, validationResult } = require("express-validator");

const router = express.Router();

router.post(
  "/create",
  [
    check("nombre_tercero", "El nombre del tercero es obligatorio.").notEmpty(),
    check("fecha", "La fecha es obligatoria.").notEmpty(),
    check("categoria", "La categoría es obligatoria.").notEmpty(),
    check("forma_pago", "La forma de pago es obligatoria.").notEmpty(),
    check("valor", "El valor es obligatorio.").notEmpty(),
    check("nit_receptor", "El NIT del receptor es obligatorio.").notEmpty(),
  ],
  async (req, res) => {
    const errors = validationResult(req);
    if (!errors.isEmpty()) {
      return res.status(400).json({ success: false, errors: errors.array() });
    }
    return createPayment(req, res);
  }
);

router.get("/all", getAllPayments);
router.get("/by-nit", getPaymentsByNit);
router.put("/:id", updatePayment);
router.delete("/:id", deletePayment);

module.exports = router;
