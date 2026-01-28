const UserModel = require("../../models/userModel");

async function getAllUsersService() {
    return await UserModel.getAllUsers();
}

async function getUserByEmailService(email) {
    return await UserModel.getUserNit(email);
}

module.exports = {getAllUsersService, getUserByEmailService};
