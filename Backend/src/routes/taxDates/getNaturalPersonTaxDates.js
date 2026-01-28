const TaxDatesModel = require("../../models/taxDatesModel");

async function getNaturalesService() {
  return await TaxDatesModel.getDeclaracionNaturales();
}

module.exports = { getNaturalesService };
