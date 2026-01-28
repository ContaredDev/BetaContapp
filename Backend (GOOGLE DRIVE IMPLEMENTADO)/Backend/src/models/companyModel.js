// COMPANYMODEL.JS
const db = require("../config/db");

const CompanyModel = {
  async createCompany(nit, razon_social, email_asociado) {
    const query = `INSERT INTO empresa (nit, razon_social, email_asociado) VALUES (?, ?, ?)`;
    const values = [nit, razon_social, email_asociado];
    await db.query(query, values);
    return { nit, razon_social, email_asociado };
  },

  async getCompaniesByNit(nit) {
    const [rows] = await db.query("SELECT * FROM empresa WHERE nit = ?", [nit]);
    return rows;
  },

  async checkCompanyByNIT(nit) {
    const [rows] = await db.query("SELECT * FROM Empresa WHERE nit = ?", [nit]);
    return rows.length ? rows[0] : null;
  },

  async getAllCompanies() {
    const [rows] = await db.query("SELECT * FROM empresa");
    return rows;
  },

  async getCompaniesByEmail(email_asociado) {
    const [rows] = await db.query(
      "SELECT * FROM empresa WHERE email_asociado = ?",
      [email_asociado]
    );
    return rows;
  },

  async updateCompany(nit, updates) {
    if (!nit) {
      throw new Error("El NIT es obligatorio.");
    }

    // Filtramos solo los campos que tienen valores definidos (evita undefined o null)
    const fields = Object.keys(updates).filter(
      (key) => updates[key] !== undefined
    );

    if (fields.length === 0) {
      throw new Error("No se proporcionaron campos para actualizar.");
    }

    // Construimos dinámicamente la consulta SQL
    const setClause = fields.map((field) => `${field} = ?`).join(", ");
    const values = fields.map((field) => updates[field]);

    const query = `UPDATE empresa SET ${setClause} WHERE nit = ?`;

    await db.query(query, [...values, nit]);

    return { nit, ...updates }; // Retorna el objeto con los datos actualizados
  },

  async deleteCompany(nit) {
    const query = "DELETE FROM empresa WHERE nit = ?";
    await db.query(query, [nit]);
    return { message: "empresa eliminada correctamente." };
  },
};

module.exports = CompanyModel;
