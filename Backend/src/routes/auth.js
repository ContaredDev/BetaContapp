const express = require("express");
const { login } = require("../controllers/authController");
const { check, validationResult } = require("express-validator");

const router = express.Router();

router.post(
    "/login",
    [
        check("email", "Debe ser un email válido.").isEmail(),
        check("password", "La contraseña es obligatoria.").notEmpty()
    ],
    async (req, res) => {
        const errors = validationResult(req);
        if (!errors.isEmpty()) {
            return res.status(400).json({ success: false, errors: errors.array() });
        }
        return login(req, res);
    }
);

module.exports = router;
