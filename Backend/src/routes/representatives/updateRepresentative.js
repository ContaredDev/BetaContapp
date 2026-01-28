const RepresentanteModel = require("../../models/representativeModel");

async function updateRepresentativeService(id, tipo_id, nombres, apellidos, email, numero_celular, suplente) {
  const existingRep = await RepresentanteModel.findRepresentativeById(id);
  if (!existingRep) {
    throw new Error("Representante no encontrado.");
  }

  const nit = existingRep.nit;
  console.log("📋 Representante existente:", existingRep);


  // Validar si se está intentando convertir a principal y ya existe uno principal diferente
  if (suplente === "0") {
    const existingPrincipal = await RepresentanteModel.existsMainRepresentative(nit);
    
    if (existingPrincipal && existingPrincipal.id !== id) {
      console.log("No se puede actualizar el representante como principal debido a que ya existe uno como principal.");
      throw new Error("No se puede actualizar el representante como principal debido a que ya existe uno como principal.");
    }
  }

  return await RepresentanteModel.updateRepresentante(id, tipo_id, nombres, apellidos, email, numero_celular, suplente);
}

module.exports = updateRepresentativeService;
