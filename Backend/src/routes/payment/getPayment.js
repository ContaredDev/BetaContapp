const PaymentModel = require("../../models/paymentModel");

async function getAllPaymentsService() {
  return await PaymentModel.getAllPayments();
}

async function getPaymentsByNitReceptor(nit) {
  return await PaymentModel.getPaymentsByNitReceptor(nit);
}

module.exports = {
  getAllPaymentsService,
  getPaymentsByNitReceptor
};
