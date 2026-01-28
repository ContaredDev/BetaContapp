const {
  getAllPaymentsService,
  getPaymentsByNitReceptor,
} = require("../routes/payment/getPayment");
const createPaymentService = require("../routes/payment/createPayment");
const updatePaymentService = require("../routes/payment/updatePayment");
const deletePaymentService = require("../routes/payment/deletePayment");

async function getAllPayments(req, res) {
  try {
    const payments = await getAllPaymentsService();
    return res.status(200).json({ success: true, data: payments });
  } catch (error) {
    return res
      .status(500)
      .json({ success: false, message: "Error obteniendo pagos." });
  }
}

async function getPaymentsByNit(req, res) {
  try {
    const { nit } = req.query;
    if (!nit) {
      return res
        .status(400)
        .json({ success: false, message: "El NIT es obligatorio." });
    }

    const payments = await getPaymentsByNitReceptor(nit);
    return res.status(200).json({ success: true, data: payments });
  } catch (error) {
    return res.status(500).json({ success: false, message: error.message });
  }
}

async function createPayment(req, res) {
  try {
    const {
      nombre_tercero,
      fecha,
      categoria,
      forma_pago,
      valor,
      descripcion,
      nit_receptor,
    } = req.body;

    await createPaymentService(
      nombre_tercero,
      fecha,
      categoria,
      forma_pago,
      valor,
      descripcion,
      nit_receptor
    );

    return res
      .status(201)
      .json({ success: true, message: "Pago creado exitosamente." });
  } catch (error) {
    return res.status(400).json({ success: false, message: error.message });
  }
}

async function updatePayment(req, res) {
  try {
    const { id } = req.params;
    const {
      nombre_tercero,
      fecha,
      categoria,
      forma_pago,
      valor,
      descripcion,
      nit_receptor,
    } = req.body;

    await updatePaymentService(
      id,
      nombre_tercero,
      fecha,
      categoria,
      forma_pago,
      valor,
      descripcion,
      nit_receptor
    );

    return res
      .status(200)
      .json({ success: true, message: "Pago actualizado correctamente." });
  } catch (error) {
    return res.status(400).json({ success: false, message: error.message });
  }
}

async function deletePayment(req, res) {
  try {
    const { id } = req.params;

    await deletePaymentService(id);
    return res
      .status(200)
      .json({ success: true, message: "Pago eliminado correctamente." });
  } catch (error) {
    return res.status(400).json({ success: false, message: error.message });
  }
}

module.exports = {
  getAllPayments,
  getPaymentsByNit,
  createPayment,
  updatePayment,
  deletePayment,
};
