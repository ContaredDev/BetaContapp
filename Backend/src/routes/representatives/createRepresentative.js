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

    // ✅ Verificar si se está intentando registrar como principal
    if (suplente === "0") {
      const existingPrincipal = await RepresentanteModel.existsMainRepresentative(nit);
      if (existingPrincipal) {
        console.log("❌ Ya existe un representante principal para este NIT");
        throw new Error("No se puede crear el representante como principal debido a que ya existe uno como principal.");
      }
    }

    // Validación del campo suplente
    if (suplente !== "1" && suplente !== "0") {
      throw new Error("El campo suplente debe ser '1' o '0' como string.");
    }

    // ✅ Crear el representante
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
