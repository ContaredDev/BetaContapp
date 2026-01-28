const createResponsabilidadFiscalService = require("../routes/fiscalResponsability/createFiscalResponsability");
const { getAllResponsabilidadesFiscalesService, getResponsabilidadFiscalByNitService } = require("../routes/fiscalResponsability/getFiscalResponsability");
const updateResponsabilidadFiscalService = require("../routes/fiscalResponsability/updateFiscalResponsability");
const deleteResponsabilidadFiscalService = require("../routes/fiscalResponsability/deleteFiscalResponsability");

async function createResponsabilidadFiscal(req, res) {
  try {
    const data = req.body;
    const result = await createResponsabilidadFiscalService(data);
    return res.status(201).json({ success: true, message: "Registro creado con éxito.", result });
  } catch (error) {
    return res.status(400).json({ success: false, message: error.message });
  }
}

async function getAllResponsabilidadesFiscales(req, res) {
  try {
    const result = await getAllResponsabilidadesFiscalesService();
    return res.status(200).json({ success: true, result });
  } catch (error) {
    return res.status(500).json({ success: false, message: "Error interno del servidor." });
  }
}

async function getResponsabilidadFiscalByNit(req, res) {
  try {
    const { nit } = req.query;
    const responsibility = await getResponsabilidadFiscalByNitService(nit);
    return res.status(200).json({ success: true, responsibility });
  } catch (error) {
    return res.status(500).json({ success: false, message: error.message });
  }
}

async function updateResponsabilidadFiscal(req, res) {
  try {
      const { nit } = req.params;
      const updates = req.body; 

      const updatedFiscalResponsibility = await updateResponsabilidadFiscalService(nit, updates);

      return res.status(200).json({
          success: true,
          message: "Responsabilidad fiscal actualizada correctamente.",
          updatedFiscalResponsibility,
      });
  } catch (error) {
      return res.status(404).json({ success: false, message: error.message });
  }
}


async function deleteResponsabilidadFiscal(req, res) {
  try {
    const { nit } = req.params;
    await deleteResponsabilidadFiscalService(nit);
    return res.status(200).json({ success: true, message: "Registro eliminado con éxito." });
  } catch (error) {
    return res.status(404).json({ success: false, message: error.message });
  }
}

module.exports = { createResponsabilidadFiscal, getAllResponsabilidadesFiscales, getResponsabilidadFiscalByNit, updateResponsabilidadFiscal, deleteResponsabilidadFiscal };
