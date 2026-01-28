const express = require("express");
const { createResponsabilidadFiscal, getAllResponsabilidadesFiscales, getResponsabilidadFiscalByNit, updateResponsabilidadFiscal, deleteResponsabilidadFiscal } = require("../../controllers/fiscalResponsabilityController");

const router = express.Router();

router.post("/create", createResponsabilidadFiscal);
router.get("/all", getAllResponsabilidadesFiscales);
router.get("/by-nit", getResponsabilidadFiscalByNit);
router.put("/:nit", updateResponsabilidadFiscal);
router.delete("/:nit", deleteResponsabilidadFiscal);

module.exports = router;
