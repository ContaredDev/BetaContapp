// routes/representatives/updateRepresentativeService.js
const RepresentanteModel = require("../../models/representativeModel");

async function updateRepresentativeService(id_representante, tipo_id, nombres, apellidos, email, numero_celular, suplente) {
  const existing = await RepresentanteModel.findRepresentativeById(id_representante);
  if (!existing) {
    throw new Error("Representante no encontrado.");
  }
  return await RepresentanteModel.updateRepresentante(id_representante, tipo_id, nombres, apellidos, email, numero_celular, suplente);
}

module.exports = updateRepresentativeService;
