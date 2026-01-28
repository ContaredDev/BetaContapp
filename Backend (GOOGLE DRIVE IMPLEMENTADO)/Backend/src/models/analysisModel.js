// src/models/analysisFinanceModel.js
const db = require("../config/db");

const AnalysisFinanceModel = {
  async createAnalysis(nit, data) {
    const query = `
      INSERT INTO analisis_financiero 
      (nit, ingresosMes, ingresosCorte, gastosCostosMes, gastosCostosCorte, utilidadMes, utilidadCorte, saldoImpuestos, saldoIVA, totalCartera, totalProveedoresYOtras)
      VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
      ON DUPLICATE KEY UPDATE 
        ingresosMes = VALUES(ingresosMes),
        ingresosCorte = VALUES(ingresosCorte),
        gastosCostosMes = VALUES(gastosCostosMes),
        gastosCostosCorte = VALUES(gastosCostosCorte),
        utilidadMes = VALUES(utilidadMes),
        utilidadCorte = VALUES(utilidadCorte),
        saldoImpuestos = VALUES(saldoImpuestos),
        saldoIVA = VALUES(saldoIVA),
        totalCartera = VALUES(totalCartera),
        totalProveedoresYOtras = VALUES(totalProveedoresYOtras)
    `;
    const values = [
      nit,
      data.ingresosMes,
      data.ingresosCorte,
      data.gastosCostosMes,
      data.gastosCostosCorte,
      data.utilidadMes,
      data.utilidadCorte,
      data.saldoImpuestos,
      data.saldoIVA,
      data.totalCartera,
      data.totalProveedoresYOtras,
    ];
    await db.query(query, values);
    return { nit, ...data };
  },

  async getAnalysis(nit) {
    const query = "SELECT * FROM analisis_financiero WHERE nit = ?";
    const [rows] = await db.query(query, [nit]);
    return rows.length ? rows[0] : null;
  },
};

module.exports = AnalysisFinanceModel;
