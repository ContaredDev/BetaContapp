const db = require("../config/db");

const UserModel = {
    async findUserByEmail(email) {
        const [rows] = await db.query("SELECT * FROM usuario WHERE email = ?", [email]);
        return rows[0]; 
    },

    async createUser(email, hashedPassword, nit) {
        const [result] = await db.query(
            "INSERT INTO usuario (email, password, nit) VALUES (?, ?, ?)",
            [email, hashedPassword, nit]
        );
        return result;
    },

    async getAllUsers() {
        const [rows] = await db.query("SELECT email, nit FROM usuario");
        return rows;
    },

    async getUserNit(email) {
        const [rows] = await db.query("SELECT nit FROM usuario WHERE email = ?", [email]);
        return rows[0]; 
    },

    async updateUser(email, hashedPassword, nit) {
        const query = nit
            ? "UPDATE usuario SET password = ?, nit = ? WHERE email = ?"
            : "UPDATE usuario SET password = ? WHERE email = ?";
    
        const params = nit ? [hashedPassword, nit, email] : [hashedPassword, email];
    
        const [result] = await db.query(query, params);
        return result;
    },

    async findCompanyByNit(nit) {
        const [rows] = await db.query("SELECT * FROM empresa WHERE nit = ?", [nit]);
        return rows.length > 0 ? rows[0] : null;
    },

    async deleteUser(email) {
        const [result] = await db.query("DELETE FROM usuario WHERE email = ?", [email]);
        return result;
    }
};

module.exports = UserModel;
