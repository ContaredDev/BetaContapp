// src/routes/taxDates/getTaxDates.js
const TaxDatesModel = require("../../models/taxDatesModel");

async function getTaxDatesService() {
  // Este método debe realizar las consultas necesarias para reconstruir el JSON a partir de las tablas.
  return await TaxDatesModel.getTaxDates();
}

async function getTaxDatesByNitService(nit, repDigits = null) {
  const lastDigit = nit.toString().slice(-1);
  return await TaxDatesModel.getTaxDatesByLastDigit(lastDigit, repDigits);
}

module.exports = { getTaxDatesService, getTaxDatesByNitService };
