// src/routes/venta/getVenta.js
const VentaModel = require("../../models/saleModel");

async function getVentaService(nit) {
  return await VentaModel.getVentaByNit(nit);
}

module.exports = { getVentaService };
