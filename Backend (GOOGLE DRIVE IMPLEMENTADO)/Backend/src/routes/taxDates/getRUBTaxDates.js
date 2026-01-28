const TaxDatesModel = require("../../models/taxDatesModel");

async function getRubService() {
  return await TaxDatesModel.getRub();
}

module.exports = { getRubService };
