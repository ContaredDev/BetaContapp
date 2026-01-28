const PaymentModel = require("../../models/paymentModel");

async function deletePaymentService(id) {
  const payment = await PaymentModel.findPaymentById(id);
  if (!payment) {
    throw new Error("Pago no encontrado.");
  }

  return await PaymentModel.deletePayment(id);
}

module.exports = deletePaymentService;
