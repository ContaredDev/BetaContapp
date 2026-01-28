const TaxDatesModel = require("../../models/taxDatesModel");

async function getIvaBimestralService() {
  return await TaxDatesModel.getIvaBimestral();
}

module.exports = { getIvaBimestralService };
