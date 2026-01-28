const ReceiptModel = require("../../models/receiptModel");

async function getAllReceiptsService() {
  return await ReceiptModel.getAllReceipts();
}

async function getReceiptsByNitReceptor(nit) {
  return await ReceiptModel.getReceiptsByNitReceptor(nit);
}

module.exports = {
  getAllReceiptsService,
  getReceiptsByNitReceptor
};
