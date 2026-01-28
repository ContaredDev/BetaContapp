const RepresentanteModel = require("../../models/representativeModel");

async function createRepresentativeService(
  id_representante,
  tipo_id,
  nombres,
  apellidos,
  email,
  numero_celular,
  suplente,
  nit
) {
  try {
    const existing = await RepresentanteModel.findRepresentativeById(id_representante);
    if (existing) {
      throw new Error("El representante ya está registrado.");
    }

    // Asegurarnos de que suplente sea "true" o "false" como string
    if (suplente !== "true" && suplente !== "false") {
      throw new Error("El campo suplente debe ser 'true' o 'false' como string.");
    }

    return await RepresentanteModel.createRepresentante(
      id_representante,
      tipo_id,
      nombres,
      apellidos,
      email,
      numero_celular,
      suplente,
      nit
    );
  } catch (error) {
    console.error("Error al crear representante:", error.message);
    throw new Error(`Error en createRepresentativeService: ${error.message}`);
  }
}


module.exports = createRepresentativeService;
