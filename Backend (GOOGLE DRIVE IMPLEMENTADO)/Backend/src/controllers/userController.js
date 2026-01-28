const { getAllUsersService, getUserByEmailService } = require("../routes/users/getUser");
const createUserService = require("../routes/users/createUser");
const updateUserService = require("../routes/users/updateUser");
const deleteUserService = require("../routes/users/deleteUser");


async function getAllUsers(req, res) {
    try {
        const users = await getAllUsersService();
        return res.status(200).json({ success: true, users });
    } catch (error) {
        return res.status(500).json({ success: false, message: "Error obteniendo usuarios." });
    }
}

async function getUserByEmail(req, res) {
    try {
        const { email } = req.params;
        const user = await getUserByEmailService(email);

        if (!user) {
            return res.status(404).json({ success: false, message: "Usuario no encontrado." });
        }

        return res.status(200).json({ success: true, user });
    } catch (error) {
        return res.status(500).json({ success: false, message: "Error obteniendo el usuario." });
    }
}

async function createUser(req, res) {
    try {
        const { email, password, nit } = req.body;

        if (!email || !password || !nit) {
            return res.status(400).json({ success: false, message: "El email, la contraseña y el NIT son obligatorios." });
        }

        await createUserService(email, password, nit);

        return res.status(201).json({ success: true, message: "Usuario creado correctamente." });
    } catch (error) {
        return res.status(400).json({ success: false, message: error.message });
    }
}

async function updateUser(req, res) {
    try {
        const { email } = req.params;
        const { newPassword, newNit } = req.body;

        if (!newPassword) {
            return res.status(400).json({ success: false, message: "La nueva contraseña es obligatoria." });
        }

        await updateUserService(email, newPassword, newNit);

        return res.status(200).json({ success: true, message: "Usuario actualizado correctamente." });
    } catch (error) {
        return res.status(400).json({ success: false, message: error.message });
    }
}

async function deleteUser(req, res) {
    try {
        const { email } = req.params;

        await deleteUserService(email);

        return res.status(200).json({ success: true, message: "Usuario eliminado correctamente." });
    } catch (error) {
        return res.status(400).json({ success: false, message: error.message });
    }
}

module.exports = { getAllUsers, getUserByEmail, createUser, updateUser, deleteUser };
