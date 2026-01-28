// COMPANY.JS
const express = require("express");
const { createCompany, getAllCompanies, getCompaniesByEmail, getCompaniesByNit, updateCompany, deleteCompany } = require("../../controllers/companyController");
const { check, validationResult } = require("express-validator");

const router = express.Router();

router.post(
    "/create",
    [
        check("nit", "El NIT es obligatorio.").notEmpty(),
        check("razon_social", "La razón social es obligatoria.").notEmpty(),
        check("email_asociado", "Debe ser un email válido.").isEmail(),
        check("nombre_representante", "El nombre del representante es obligatorio.").notEmpty(),
        check("numero_celular", "El número de celular es obligatorio.").notEmpty(),
    ],
    async (req, res) => {
        const errors = validationResult(req);
        if (!errors.isEmpty()) {
            return res.status(400).json({ success: false, errors: errors.array() });
        }
        return createCompany(req, res);
    }
);

router.get("/by-email", getCompaniesByEmail)
router.get("/by-nit", getCompaniesByNit)
router.get("/all", getAllCompanies);
router.put("/:nit", updateCompany);
router.delete("/:nit", deleteCompany);

module.exports = router;
