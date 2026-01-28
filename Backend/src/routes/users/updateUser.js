const bcrypt = require("bcryptjs");
const UserModel = require("../../models/userModel");

async function updateUserService(email, newPassword, newNit) {
    const user = await UserModel.findUserByEmail(email);
    if (!user) {
        throw new Error("Usuario no encontrado.");
    }

    const salt = await bcrypt.genSalt(10);
    const hashedPassword = await bcrypt.hash(newPassword, salt);

    if (newNit) {
        const existingCompany = await UserModel.findCompanyByNit(newNit);
        if (!existingCompany) {
            throw new Error("No se encontró una empresa con el NIT proporcionado.");
        }
    }

    return await UserModel.updateUser(email, hashedPassword, newNit);
}

module.exports = updateUserService;
