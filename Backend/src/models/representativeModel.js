// models/representativeModel.js
const db = require("../config/db");

const RepresentanteModel = {
  // Método para crear un representante, recibiendo todos los campos:
  // id_representante, tipo_id, nombres, apellidos, email y numero_celular.
  async createRepresentante(
    id_representante,
    tipo_id,
    nombres,
    apellidos,
    email,
    numero_celular,
    suplente,
    nit
  ) {
    const query = `
      INSERT INTO representante_legal (id, tipo_id, nombres, apellidos, email, numero_celular, suplente, nit)
      VALUES (?, ?, ?, ?, ?, ?, ?, ?)
    `;
    const values = [
      id_representante,
      tipo_id,
      nombres,
      apellidos,
      email,
      numero_celular,
      suplente,
      nit,
    ];
    await db.query(query, values);
    return {
      id: id_representante,
      tipo_id,
      nombres,
      apellidos,
      email,
      numero_celular,
      suplente,
      nit,
    };
  },

  // Buscar un representante por su id (número de identificación)
  async findRepresentativeById(id_representante) {
    const [rows] = await db.query(
      "SELECT * FROM representante_legal WHERE id = ?",
      [id_representante]
    );
    return rows.length ? rows[0] : null;
  },

  // Obtener todos los representantes
  async getAllRepresentantes() {
    const [rows] = await db.query("SELECT * FROM representante_legal");
    return rows;
  },

  // Obtener un representante específico por email
  async findRepresentativeByEmail(email) {
    const [rows] = await db.query(
      "SELECT * FROM representante_legal WHERE email = ?",
      [email]
    );
    return rows.length ? rows[0] : null;
  },

  // Obtener todos los representantes por NIT
  async findRepresentativesByNit(nit) {
    const [rows] = await db.query(
      "SELECT * FROM representante_legal WHERE nit = ?",
      [nit]
    );
    return rows; // Ahora devuelve todos los registros en un array
  },

  // Actualizar un representante (por su id)
  async updateRepresentante(
    id_representante,
    tipo_id,
    nombres,
    apellidos,
    email,
    numero_celular,
    suplente
  ) {
    const query = `
      UPDATE representante_legal
      SET tipo_id = ?, nombres = ?, apellidos = ?, email = ?, numero_celular = ?, suplente = ?
      WHERE id = ?
    `;
    await db.query(query, [
      tipo_id,
      nombres,
      apellidos,
      email,
      numero_celular,
      suplente,
      id_representante,
    ]);
    return {
      id: id_representante,
      tipo_id,
      nombres,
      apellidos,
      email,
      numero_celular,
      suplente,
    };
  },

  // Eliminar un representante (por su id)
  async deleteRepresentante(id_representante) {
    const query = "DELETE FROM representante_legal WHERE id = ?";
    await db.query(query, [id_representante]);
    return { message: "Representante eliminado correctamente." };
  },

  // Verificar si ya existe un representante principal para un NIT
  async existsMainRepresentative(nit) {
    const query = `SELECT * FROM representante_legal WHERE nit = ? AND suplente = "0" LIMIT 1`;
    console.log("📦 Ejecutando query:", query);
    console.log("🔍 Con parámetros:", [nit]);

    const [rows] = await db.query(query, [nit]);
    return rows.length ? rows[0] : null;
  },
};

module.exports = RepresentanteModel;
