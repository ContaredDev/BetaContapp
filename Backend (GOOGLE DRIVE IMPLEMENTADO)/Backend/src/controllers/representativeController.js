// controllers/representativeController.js
const createRepresentativeService = require("../routes/representatives/createRepresentative");
const { getAllRepresentativesService, getRepresentativeByEmailService, getRepresentativesByNitService } = require("../routes/representatives/getRepresentative");
const updateRepresentativeService = require("../routes/representatives/updateRepresentative");
const deleteRepresentativeService = require("../routes/representatives/deleteRepresentative");

async function createRepresentative(req, res) {
  try {
    const {
      id_representante,
      tipo_id_representante,
      nombre_representante,
      apellidos_representante,
      email_asociado,
      numero_celular,
      suplente,
      nit
    } = req.body;
    const representative = await createRepresentativeService(
      id_representante,
      tipo_id_representante,
      nombre_representante,
      apellidos_representante,
      email_asociado,
      numero_celular,
      suplente,
      nit
    );
    return res.status(201).json({
      success: true,
      message: "Representante creado correctamente.",
      representative
    });
  } catch (error) {
    return res.status(400).json({ success: false, message: error.message });
  }
}

async function getAllRepresentatives(req, res) {
  try {
    const representatives = await getAllRepresentativesService();
    return res.status(200).json({ success: true, representatives });
  } catch (error) {
    return res.status(500).json({ success: false, message: error.message });
  }
}

async function getRepresentativeByEmail(req, res) {
  try {
    const { email } = req.query;
    if (!email) {
      return res.status(400).json({ success: false, message: "Email requerido." });
    }
    const representative = await getRepresentativeByEmailService(email);
    if (!representative) {
      return res.status(404).json({ success: false, message: "Representante no encontrado." });
    }
    return res.status(200).json({ success: true, representative });
  } catch (error) {
    return res.status(500).json({ success: false, message: error.message });
  }
}

async function getRepresentativesByNit(req, res) {
  try {
    const { nit } = req.query;
    if (!nit) {
      return res.status(400).json({ success: false, message: "NIT requerido." });
    }

    const representatives = await getRepresentativesByNitService(nit);

    if (!representatives.length) {
      return res.status(404).json({ success: false, message: "No se encontraron representantes." });
    }

    return res.status(200).json({ success: true, representatives });
  } catch (error) {
    return res.status(500).json({ success: false, message: error.message });
  }
}


async function updateRepresentative(req, res) {
  try {
    const { id } = req.params;
    const {
      tipo_id,    // Cambiado de tipo_id_representante a tipo_id
      nombres,    // Cambiado de nombre_representante a nombres
      apellidos,  // Cambiado de apellidos_representante a apellidos
      email,      // Cambiado de email_asociado a email
      numero_celular,
      suplente
    } = req.body;

    const representative = await updateRepresentativeService(
      id,
      tipo_id,
      nombres,
      apellidos,
      email,
      numero_celular,
      suplente
    );

    return res.status(200).json({
      success: true,
      message: "Representante actualizado correctamente.",
      representative
    });
  } catch (error) {
    return res.status(404).json({ success: false, message: error.message });
  }
}


async function deleteRepresentative(req, res) {
  try {
    const { id } = req.params;
    await deleteRepresentativeService(id);
    return res.status(200).json({ success: true, message: "Representante eliminado correctamente." });
  } catch (error) {
    return res.status(404).json({ success: false, message: error.message });
  }
}

module.exports = {
  createRepresentative,
  getAllRepresentatives,
  getRepresentativeByEmail,
  getRepresentativesByNit,
  updateRepresentative,
  deleteRepresentative
};
