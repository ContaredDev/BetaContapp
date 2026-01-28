const ResponsabilidadFiscalModel = require("../../models/fiscalResponsabilityModel");

async function deleteResponsabilidadFiscalService(nit) {
  const existing = await ResponsabilidadFiscalModel.getResponsabilidadFiscalByNit(nit);
  if (!existing.length) {
    throw new Error("No se encontró la responsabilidad fiscal.");
  }
  return await ResponsabilidadFiscalModel.deleteResponsabilidadFiscal(nit);
}

module.exports = deleteResponsabilidadFiscalService;
