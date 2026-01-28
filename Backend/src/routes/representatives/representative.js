// routes/representatives/representativeRoutes.js
const express = require("express");
const { check, validationResult } = require("express-validator");
const { createRepresentative, getAllRepresentatives, updateRepresentative, deleteRepresentative, getRepresentativeByEmail, getRepresentativesByNit } = require("../../controllers/representativeController");

const router = express.Router();

router.post(
  "/create",
  [
    check("id_representante", "La identificación del representante es obligatoria.").notEmpty(),
    check("tipo_id_representante", "El tipo de identificación es obligatorio.").notEmpty(),
    check("nombre_representante", "El nombre es obligatorio.").notEmpty(),
    check("apellidos_representante", "Los apellidos son obligatorios.").notEmpty(),
    check("email_asociado", "Debe ser un email válido.").isEmail(),
    check("numero_celular", "El número de celular es obligatorio.").notEmpty(),
    check("suplente", "Indica si es el representante suplente.").notEmpty(),
  ],
  (req, res) => {
    const errors = validationResult(req);
    if (!errors.isEmpty()) {
      return res.status(400).json({ success: false, errors: errors.array() });
    }
    return createRepresentative(req, res);
  }
);

router.get("/all", getAllRepresentatives);
router.get("/by-email", getRepresentativeByEmail);
router.get("/by-nit", getRepresentativesByNit);
router.put("/:id", updateRepresentative);
router.delete("/:id", deleteRepresentative);

module.exports = router;
