const express = require("express");
const { getAllUsers, getUserByEmail, createUser, updateUser, deleteUser } = require("../../controllers/userController");
const { check, validationResult } = require("express-validator");

const router = express.Router();

// Obtener todos los usuarios
router.get("/all", getAllUsers);

// Obtener usuario por email
router.get("/:email", getUserByEmail);

// Crear usuario
router.post(
    "/create",
    [
        check("email", "Debe ser un email válido.").isEmail(),
        check("password", "La contraseña debe tener al menos 6 caracteres.").isLength({ min: 6 })
    ],
    async (req, res) => {
        const errors = validationResult(req);
        if (!errors.isEmpty()) {
            return res.status(400).json({ success: false, errors: errors.array() });
        }
        return createUser(req, res);
    }
);

// Actualizar contraseña
router.put(
    "/:email",
    [
        check("newPassword", "La nueva contraseña debe tener al menos 6 caracteres.").isLength({ min: 6 })
    ],
    async (req, res) => {
        const errors = validationResult(req);
        if (!errors.isEmpty()) {
            return res.status(400).json({ success: false, errors: errors.array() });
        }
        return updateUser(req, res);
    }
);

// Eliminar usuario
router.delete("/:email", deleteUser);

module.exports = router;
