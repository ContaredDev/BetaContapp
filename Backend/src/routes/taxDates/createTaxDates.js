// src/routes/taxDates/createTaxDates.js
const TaxDatesModel = require("../../models/taxDatesModel");

async function createTaxDatesService(jsonFinal) {
  // Aquí se delega al modelo la responsabilidad de borrar datos existentes
  // e insertar los nuevos registros.
  return await TaxDatesModel.createTaxDates(jsonFinal);
}

module.exports = { createTaxDatesService };
