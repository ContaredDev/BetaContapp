const db = require("../config/db");

const VentaModel = {
  async createVenta(nit, semana1, semana2, semana3, semana4) {
    // Eliminar si ya existe
    await db.query("DELETE FROM venta WHERE nit = ?", [nit]);

    // Insertar nueva fila
    const query = `
      INSERT INTO venta (nit, semana1, semana2, semana3, semana4)
      VALUES (?, ?, ?, ?, ?)
    `;
    await db.query(query, [nit, semana1, semana2, semana3, semana4]);
    return { nit, semana1, semana2, semana3, semana4 };
  },

  async getVentaByNit(nit) {
    const [rows] = await db.query("SELECT * FROM venta WHERE nit = ?", [nit]);
    return rows.length > 0 ? rows[0] : null;
  }
};

module.exports = VentaModel;
