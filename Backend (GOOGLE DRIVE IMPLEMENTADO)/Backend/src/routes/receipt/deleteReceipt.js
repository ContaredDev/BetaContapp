const ReceiptModel = require("../../models/receiptModel");

async function deleteReceiptService(id) {
  const receipt = await ReceiptModel.findReceiptById(id);
  if (!receipt) {
    throw new Error("Factura no encontrada.");
  }

  return await ReceiptModel.deleteReceipt(id);
}

module.exports = deleteReceiptService;
