const ReceiptModel = require("../../models/receiptModel");

async function updateReceiptService(id, nombre_emisor, nit_emisor, descripcion, fecha_compra, valor_total, iva, ica, medio_pago, url, nit_receptor) {
  const receipt = await ReceiptModel.findReceiptById(id);
  if (!receipt) {
    throw new Error("Factura no encontrada.");
  }

  return await ReceiptModel.updateReceipt(id, nombre_emisor, nit_emisor, descripcion, fecha_compra, valor_total, iva, ica, medio_pago, url, nit_receptor);
}

module.exports = updateReceiptService;
