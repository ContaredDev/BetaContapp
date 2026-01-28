// controllers/companyController.js
const createCompanyService = require("../routes/companies/createCompany");
const { getAllCompaniesService, getCompaniesByEmailService, getCompaniesByNitService } = require("../routes/companies/getCompany");
const updateCompanyService = require("../routes/companies/updateCompany");
const deleteCompanyService = require("../routes/companies/deleteCompany");

async function createCompany(req, res) {
  try {
    console.log("Request Body:", req.body);
    const {
      nit,
      razon_social,
      email_asociado,
      id_representante,
      tipo_id_representante,
      nombre_representante,
      apellidos_representante,
      numero_celular,
      suplente
    } = req.body;
    
    // Llamamos a la función de servicio con el orden correcto:
    const company = await createCompanyService(
      nit,
      razon_social,
      email_asociado,
      id_representante,
      tipo_id_representante,
      nombre_representante,
      apellidos_representante,
      numero_celular,
      suplente
    );
    
    return res.status(201).json({ success: true, message: "Empresa registrada exitosamente.", company });
  } catch (error) {
    console.error("Error en createCompany:", error);
    return res.status(400).json({ success: false, message: error.message });
  }
}

async function getAllCompanies(req, res) {
  try {
    const companies = await getAllCompaniesService();
    return res.status(200).json({ success: true, companies });
  } catch (error) {
    return res.status(500).json({ success: false, message: "Error interno del servidor." });
  }
}

async function getCompaniesByEmail(req, res) {
  try {
    const { email_asociado } = req.query;
    if (!email_asociado) {
      return res.status(400).json({ success: false, message: "El email es requerido." });
    }
    
    const companies = await getCompaniesByEmailService(email_asociado);
    
    return res.status(200).json({ success: true, companies });
  } catch (error) {
    return res.status(500).json({ success: false, message: error.message });
  }
}

async function getCompaniesByNit(req, res) {
  try {
    const { nit } = req.query;
    if (!nit) {
      return res.status(400).json({ success: false, message: "El nit es requerido." });
    }
    
    const companies = await getCompaniesByNitService(nit);
    
    return res.status(200).json({ success: true, companies });
  } catch (error) {
    return res.status(500).json({ success: false, message: error.message });
  }
}

async function updateCompany(req, res) {
  try {
    const { nit } = req.params;
    const updates = req.body; // Contiene solo los campos que se desean modificar

    const updatedCompany = await updateCompanyService(nit, updates);

    return res.status(200).json({
      success: true,
      message: "Empresa actualizada correctamente.",
      updatedCompany,
    });
  } catch (error) {
    return res.status(404).json({ success: false, message: error.message });
  }
}


async function deleteCompany(req, res) {
  try {
    const { nit } = req.params;
    await deleteCompanyService(nit);
    return res.status(200).json({ success: true, message: "Empresa eliminada correctamente." });
  } catch (error) {
    return res.status(404).json({ success: false, message: error.message });
  }
}

module.exports = { createCompany, getAllCompanies, updateCompany, deleteCompany, getCompaniesByEmail, getCompaniesByNit };
