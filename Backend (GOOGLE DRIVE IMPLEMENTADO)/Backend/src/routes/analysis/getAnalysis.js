// src/routes/analysisFinance/getAnalysis.js
const AnalysisFinanceModel = require("../../models/analysisModel");

async function getAnalysisService(nit) {
  return await AnalysisFinanceModel.getAnalysis(nit);
}

module.exports = { getAnalysisService };
