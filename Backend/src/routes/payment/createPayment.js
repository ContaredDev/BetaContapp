const PaymentModel = require("../../models/paymentModel");

async function createPaymentService(nombre_tercero, fecha, categoria, forma_pago, valor, descripcion, nit_receptor) {
  return await PaymentModel.createPayment(nombre_tercero, fecha, categoria, forma_pago, valor, descripcion, nit_receptor);
}

module.exports = createPaymentService;
