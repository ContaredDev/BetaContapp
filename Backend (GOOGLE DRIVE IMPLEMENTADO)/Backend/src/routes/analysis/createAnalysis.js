// src/routes/analysisFinance/createAnalysis.js
const AnalysisFinanceModel = require("../../models/analysisModel");

async function createAnalysisService(nit, analysisData) {
  return await AnalysisFinanceModel.createAnalysis(nit, analysisData);
}

module.exports = { createAnalysisService };
