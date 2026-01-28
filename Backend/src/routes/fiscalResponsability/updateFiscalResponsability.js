const ResponsabilidadFiscalModel = require("../../models/fiscalResponsabilityModel");

async function updateResponsabilidadFiscalService(nit, updates) {
    const existing = await ResponsabilidadFiscalModel.getResponsabilidadFiscalByNit(nit);
    if (!existing) {
        throw new Error("No se encontró la responsabilidad fiscal.");
    }

    // 🔹 Eliminar id y nit de updates
    delete updates.id;
    delete updates.nit;

    // 🔹 Convertir fecha al formato correcto si está presente
    if (updates.fecha_registro_unico_beneficiario) {
        updates.fecha_registro_unico_beneficiario = updates.fecha_registro_unico_beneficiario.split("T")[0]; // YYYY-MM-DD
    }

    return await ResponsabilidadFiscalModel.updateResponsabilidadFiscal(nit, updates);
}

module.exports = updateResponsabilidadFiscalService;
