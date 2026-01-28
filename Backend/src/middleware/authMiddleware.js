const jwt = require("jsonwebtoken");

function verifyToken(req, res, next) {
    const token = req.header("Authorization");

    console.log("🔍 Token recibido:", token); // Debug: Verificar si el token está presente

    if (!token) {
        console.log("❌ No se proporcionó un token.");
        return res.status(401).json({ success: false, message: "Acceso denegado. Token no proporcionado." });
    }

    try {
        // Eliminar "Bearer " si está presente en el token
        const cleanToken = token.replace("Bearer ", "");
        console.log("🔍 Token limpio:", cleanToken);

        // Verificar y decodificar el token
        const decoded = jwt.verify(cleanToken, process.env.JWT_SECRET);
        console.log("✅ Token válido. Datos decodificados:", decoded);

        // Guardar los datos en req.user para usarlos en las rutas protegidas
        req.user = decoded;
        next();
    } catch (error) {
        console.log("❌ Error al verificar token:", error.message);
        return res.status(403).json({ success: false, message: "Token inválido." });
    }
}

module.exports = verifyToken;
