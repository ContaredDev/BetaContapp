// src/routes/venta/createVenta.js
const VentaModel = require("../../models/saleModel");

async function createVentaService(nit, semana1, semana2, semana3, semana4) {
  return await VentaModel.createVenta(nit, semana1, semana2, semana3, semana4);
}

module.exports = { createVentaService };
