const TaxDatesModel = require("../../models/taxDatesModel");

async function getRstAnualService() {
  return await TaxDatesModel.getRstAnual();
}

module.exports = { getRstAnualService };
