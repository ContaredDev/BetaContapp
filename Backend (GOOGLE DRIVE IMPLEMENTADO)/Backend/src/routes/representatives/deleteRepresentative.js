// routes/representatives/deleteRepresentativeService.js
const RepresentanteModel = require("../../models/representativeModel");

async function deleteRepresentativeService(id_representante) {
  const existing = await RepresentanteModel.findRepresentativeById(id_representante);
  if (!existing) {
    throw new Error("Representante no encontrado.");
  }
  return await RepresentanteModel.deleteRepresentante(id_representante);
}

module.exports = deleteRepresentativeService;
