const db = require("../config/db");

const ResponsabilidadFiscalModel = {
  async createResponsabilidadFiscal(data) {
    const query = `
      INSERT INTO responsabilidad_fiscal 
      (nit, responsable_exogena, registro_unico_beneficiario, fecha_registro_unico_beneficiario, 
       otra_responsabilidad_fiscal, regimen_tributario, responsable_aduanero, responsabilidad_iva, 
       periodicidad_iva, retefuente_agente_retenedor, reteica_agente_retenedor, 
       periodicidad_reteica, responsable_industria_comercio, ciudad_industria_comercio, periodicidad_industria_comercio) 
      VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
    `;
    const values = [
      data.nit,
      data.responsable_exogena,
      data.registro_unico_beneficiario,
      data.fecha_registro_unico_beneficiario,
      data.otra_responsabilidad_fiscal,
      data.regimen_tributario,
      data.responsable_aduanero,
      data.responsabilidad_iva,
      data.periodicidad_iva,
      data.retefuente_agente_retenedor,
      data.reteica_agente_retenedor,
      data.periodicidad_reteica,
      data.responsable_industria_comercio,
      data.ciudad_industria_comercio,
      data.periodicidad_industria_comercio,
    ];
    await db.query(query, values);
    return data;
  },

  async getResponsabilidadFiscalByNit(nit) {
    const [rows] = await db.query(
      "SELECT * FROM responsabilidad_fiscal WHERE nit = ?",
      [nit]
    );
    return rows;
  },

  async getAllResponsabilidadesFiscales() {
    const [rows] = await db.query("SELECT * FROM responsabilidad_fiscal");
    return rows;
  },

  async updateResponsabilidadFiscal(nit, updates) {
    if (!nit) {
      throw new Error("El NIT es obligatorio.");
    }

    // 🔹 Filtramos solo los campos válidos
    const validColumns = [
      "responsable_exogena",
      "registro_unico_beneficiario",
      "fecha_registro_unico_beneficiario",
      "otra_responsabilidad_fiscal",
      "regimen_tributario",
      "responsable_aduanero",
      "responsabilidad_iva",
      "periodicidad_iva",
      "retefuente_agente_retenedor",
      "reteica_agente_retenedor",
      "periodicidad_reteica",
      "responsable_industria_comercio",
      "ciudad_industria_comercio",
      "periodicidad_industria_comercio",
    ];

    const fields = Object.keys(updates).filter(
      (key) => validColumns.includes(key) && updates[key] !== undefined
    );

    if (fields.length === 0) {
      throw new Error("No se proporcionaron campos válidos para actualizar.");
    }

    // 🔹 Construimos la consulta SQL dinámicamente
    const setClause = fields.map((field) => `${field} = ?`).join(", ");
    const values = fields.map((field) => updates[field]);

    const query = `UPDATE responsabilidad_fiscal SET ${setClause} WHERE nit = ?`;

    console.log("📌 Consulta SQL generada:", query);
    console.log("📊 Valores:", [...values, nit]);

    const [result] = await db.query(query, [...values, nit]);

    console.log("🛠 Filas afectadas:", result.affectedRows);
    if (result.affectedRows === 0) {
      throw new Error(
        "No se realizó la actualización. Verifica si los datos ya son los mismos."
      );
    }

    return { nit, ...updates };
  },

  async deleteResponsabilidadFiscal(nit) {
    await db.query("DELETE FROM responsabilidad_fiscal WHERE nit = ?", [nit]);
    return { message: "Responsabilidad fiscal eliminada correctamente." };
  },
};

module.exports = ResponsabilidadFiscalModel;
