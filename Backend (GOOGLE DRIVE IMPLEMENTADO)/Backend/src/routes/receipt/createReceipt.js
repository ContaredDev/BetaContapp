const ReceiptModel = require("../../models/receiptModel");

async function createReceiptService(nombre_emisor, nit_emisor, descripcion, fecha_compra, valor_total, iva, ica, medio_pago, url, nit_receptor) {
  return await ReceiptModel.createReceipt(nombre_emisor, nit_emisor, descripcion, fecha_compra, valor_total, iva, ica, medio_pago, url, nit_receptor);
}

module.exports = createReceiptService;
