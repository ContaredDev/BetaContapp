const db = require("../config/db");

const PaymentModel = {
  async findPaymentById(id) {
    const [rows] = await db.query("SELECT * FROM pago WHERE id = ?", [id]);
    return rows[0];
  },

  async getAllPayments() {
    const [rows] = await db.query("SELECT * FROM pago");
    return rows;
  },

  async getPaymentsByNitReceptor(nit_receptor) {
    const [rows] = await db.query("SELECT * FROM pago WHERE nit_receptor = ?", [
      nit_receptor,
    ]);
    return rows;
  },

  async createPayment(
    nombre_tercero,
    fecha,
    categoria,
    forma_pago,
    valor,
    descripcion,
    nit_receptor
  ) {
    const [result] = await db.query(
      `INSERT INTO pago (nombre_tercero, fecha, categoria, forma_pago, valor, descripcion, nit_receptor)
           VALUES (?, ?, ?, ?, ?, ?, ?)`,
      [
        nombre_tercero,
        fecha,
        categoria,
        forma_pago,
        valor,
        descripcion,
        nit_receptor,
      ]
    );
    return result;
  },

  async updatePayment(
    id,
    nombre_tercero,
    fecha,
    categoria,
    forma_pago,
    valor,
    descripcion,
    nit_receptor
  ) {
    const [result] = await db.query(
      `UPDATE pago SET nombre_tercero = ?, fecha = ?, categoria = ?, forma_pago = ?, valor = ?, descripcion = ?, nit_receptor = ?
           WHERE id = ?`,
      [
        nombre_tercero,
        fecha,
        categoria,
        forma_pago,
        valor,
        descripcion,
        nit_receptor,
        id,
      ]
    );
    return result;
  },

  async deletePayment(id) {
    const [result] = await db.query("DELETE FROM pago WHERE id = ?", [id]);
    return result;
  },
};

module.exports = PaymentModel;
