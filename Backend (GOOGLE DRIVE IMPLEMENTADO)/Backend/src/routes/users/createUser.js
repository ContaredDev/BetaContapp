const bcrypt = require("bcryptjs");
const UserModel = require("../../models/userModel");

async function createUserService(email, password, nit) {
    const existingUser = await UserModel.findUserByEmail(email);
    if (existingUser) {
        throw new Error("El usuario ya está registrado.");
    }

    const existingCompany = await UserModel.findCompanyByNit(nit);
    if (!existingCompany) {
        throw new Error("No se encontró una empresa con el NIT proporcionado.");
    }

    const hashedPassword = await bcrypt.hash(password, 10);
    await UserModel.createUser(email, hashedPassword, nit);

    return { message: "Usuario creado exitosamente." };
}

module.exports = createUserService;
