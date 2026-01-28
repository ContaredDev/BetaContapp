const TaxDatesModel = require("../../models/taxDatesModel");

async function getIvaCuatrimestralService() {
  return await TaxDatesModel.getIvaCuatrimestral();
}

module.exports = { getIvaCuatrimestralService };
