const PaymentModel = require("../../models/paymentModel");

async function updatePaymentService(id, nombre_tercero, fecha, categoria, forma_pago, valor, descripcion, nit_receptor) {
  const payment = await PaymentModel.findPaymentById(id);
  if (!payment) {
    throw new Error("Pago no encontrado.");
  }

  return await PaymentModel.updatePayment(id, nombre_tercero, fecha, categoria, forma_pago, valor, descripcion, nit_receptor);
}

module.exports = updatePaymentService;
