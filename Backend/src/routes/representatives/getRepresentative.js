// routes/representatives/getRepresentative.js
const RepresentanteModel = require("../../models/representativeModel");

async function getAllRepresentativesService() {
  return await RepresentanteModel.getAllRepresentantes();
}

async function getRepresentativeByEmailService(email) {
  return await RepresentanteModel.findRepresentativeByEmail(email); // Ahora esta función sí existe
}

async function getRepresentativesByNitService(nit) {
  return await RepresentanteModel.findRepresentativesByNit(nit);
}


module.exports = { getAllRepresentativesService, getRepresentativeByEmailService, getRepresentativesByNitService };
