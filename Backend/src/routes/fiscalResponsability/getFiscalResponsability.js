const ResponsabilidadFiscalModel = require("../../models/fiscalResponsabilityModel");

async function getAllResponsabilidadesFiscalesService() {
  return await ResponsabilidadFiscalModel.getAllResponsabilidadesFiscales();
}

async function getResponsabilidadFiscalByNitService(nit) {
  return await ResponsabilidadFiscalModel.getResponsabilidadFiscalByNit(nit);
}

module.exports = { getAllResponsabilidadesFiscalesService, getResponsabilidadFiscalByNitService };
