const UserModel = require("../../models/userModel");

async function deleteUserService(email) {
    const user = await UserModel.findUserByEmail(email);
    if (!user) {
        throw new Error("Usuario no encontrado.");
    }

    return await UserModel.deleteUser(email);
}

module.exports = deleteUserService;
