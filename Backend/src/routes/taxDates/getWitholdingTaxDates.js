const TaxDatesModel = require("../../models/taxDatesModel");

async function getRetencionService() {
  return await TaxDatesModel.getRetencionFuente();
}

module.exports = { getRetencionService };
