const TaxDatesModel = require("../../models/taxDatesModel");

async function getRstBimestralService() {
  return await TaxDatesModel.getRstBimestral();
}

module.exports = { getRstBimestralService };
