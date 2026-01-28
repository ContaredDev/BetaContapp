const TaxDatesModel = require("../../models/taxDatesModel");

async function getJuridicasService() {
  return await TaxDatesModel.getDeclaracionJuridicas();
}

module.exports = { getJuridicasService };
