const ResponsabilidadFiscalModel = require("../../models/fiscalResponsabilityModel");

async function createResponsabilidadFiscalService(data) {
  try {
    // Verifica si ya existe un registro de responsabilidad fiscal para el NIT proporcionado
    const existing = await ResponsabilidadFiscalModel.getResponsabilidadFiscalByNit(data.nit);
    if (existing.length) {
      throw new Error("Ya existe un registro de responsabilidad fiscal para esta empresa.");
    }

    // Crea el nuevo registro de responsabilidad fiscal
    return await ResponsabilidadFiscalModel.createResponsabilidadFiscal(data);
    
  } catch (error) {
    console.error("Error al crear responsabilidad fiscal:", error.message);

    // Lanza un error personalizado para que el controlador lo maneje adecuadamente
    throw new Error(`Error en createResponsabilidadFiscalService: ${error.message}`);
  }
}

module.exports = createResponsabilidadFiscalService;
