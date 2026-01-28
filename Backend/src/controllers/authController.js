const bcrypt = require("bcryptjs");
const jwt = require("jsonwebtoken");
const UserModel = require("../models/userModel");

async function login(req, res) {
    try {
        const { email, password } = req.body;

        console.log("🔍 Intentando iniciar sesión con:", { email, password });

        // 1️⃣ Verificar si el usuario existe
        const user = await UserModel.findUserByEmail(email);
        console.log("🔍 Usuario encontrado en BD:", user);

        if (!user) {
            console.log("❌ Usuario no encontrado en la base de datos.");
            return res.status(404).json({ success: false, message: "Usuario no encontrado." });
        }

        // 2️⃣ Comparar contraseña
        const isMatch = await bcrypt.compare(password, user.password);
        console.log("🔍 Comparando contraseñas:", { ingresada: password, almacenada: user.password });
        console.log("🔍 Resultado de comparación:", isMatch);

        if (!isMatch) {
            console.log("❌ Contraseña incorrecta.");
            return res.status(401).json({ success: false, message: "Credenciales inválidas." });
        }

        // 3️⃣ Generar Token JWT
        const token = jwt.sign({ email: user.email }, process.env.JWT_SECRET, { expiresIn: "7d" });
        console.log("✅ Token generado:", token);

        // 4️⃣ Responder con token
        return res.status(200).json({
            success: true,
            message: "Inicio de sesión exitoso.",
            token
        });

    } catch (error) {
        console.error("❌ Error en login:", error.message);
        return res.status(error.status || 500).json({
            success: false,
            message: error.message || "Error interno del servidor."
        });
    }
}

module.exports = { login };
