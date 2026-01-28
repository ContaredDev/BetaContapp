// src/controllers/analysisController.js
const { createAnalysisService } = require("../routes/analysis/createAnalysis");
const { getAnalysisService } = require("../routes/analysis/getAnalysis");
const fs = require("fs");

function parseFinancialTxt(content) {
  // Separamos por líneas
  const lines = content.split(/\r?\n/).map(line => line.trim()).filter(line => line !== "");

  // Variables a extraer
  let ingresosMes = 0;
  let ingresosCorte = 0;
  let gastosCostosMes = 0;
  let gastosCostosCorte = 0;
  let utilidadMes = 0;
  let utilidadCorte = 0;
  let saldoImpuestos = 0;
  let saldoIVA = 0;
  let totalCartera = 0;
  let totalProveedoresYOtras = 0;

  // Indicadores para secciones
  let inAcumulados = false;
  let inImpuestos = false;
  let inIVA = false;
  let inOtrosDatos = false;

  // Campos a sumar para gastos y costos
  const gastoCostoFields = [
    "Gastos Administración",
    "Gastos Ventas",
    "Gastos Financieros / Diversos",
    "Costos Operativos",
    "Costos Producción (M. Obra)"
  ];

  lines.forEach((line) => {
    if (/^Acumulados$/i.test(line)) {
      inAcumulados = true;
      inImpuestos = false;
      inIVA = false;
      inOtrosDatos = false;
      return;
    }
    if (/^Impuestos$/i.test(line)) {
      inAcumulados = false;
      inImpuestos = true;
      return;
    }
    if (/^IVA$/i.test(line)) {
      inAcumulados = false;
      inIVA = true;
      return;
    }
    if (/^Otros Datos a Tener en Cuenta$/i.test(line)) {
      inAcumulados = false;
      inImpuestos = false;
      inIVA = false;
      inOtrosDatos = true;
      return;
    }

    if (inAcumulados) {
      if (/^CUENTA/i.test(line)) return;
      const cols = line.split("\t").map(c => c.trim());
      const cuenta = cols[0];
      if (/^Ingresos$/i.test(cuenta)) {
        ingresosMes = parseInt(cols[2].replace(/,/g, "")) || 0;
        ingresosCorte = parseInt(cols[3].replace(/,/g, "")) || 0;
      }
      if (gastoCostoFields.some(field => new RegExp(field, "i").test(cuenta))) {
        const mes = parseInt(cols[2].replace(/,/g, "")) || 0;
        const corte = parseInt(cols[3].replace(/,/g, "")) || 0;
        gastosCostosMes += mes;
        gastosCostosCorte += corte;
      }
      if (/^UTILIDAD\/PERDIDA$/i.test(cuenta)) {
        utilidadMes = parseInt(cols[2].replace(/,/g, "")) || 0;
        utilidadCorte = parseInt(cols[3].replace(/,/g, "")) || 0;
      }
    }

    if (inImpuestos) {
      if (/Saldo a Favor/i.test(line) || /Valor proyectado a pagar/i.test(line)) {
        const cols = line.split("\t").map(c => c.trim());
        saldoImpuestos = parseInt(cols[1].replace(/,/g, "")) || 0;
      }
    }

    if (inIVA) {
      if (/Saldo Estimado IVA/i.test(line)) {
        const match = line.match(/([0-9,]+)/);
        if (match) {
          saldoIVA = parseInt(match[1].replace(/,/g, "")) || 0;
        }
      }
    }

    if (inOtrosDatos) {
      if (/Total Cartera/i.test(line)) {
        const cols = line.split("\t").map(c => c.trim());
        totalCartera = parseInt(cols[1].replace(/,/g, "")) || 0;
      }
      if (/Total Proveedores/i.test(line)) {
        const cols = line.split("\t").map(c => c.trim());
        totalProveedoresYOtras += parseInt(cols[1].replace(/,/g, "")) || 0;
      }
      if (/Total otras Cuentas por Pagar/i.test(line)) {
        const cols = line.split("\t").map(c => c.trim());
        totalProveedoresYOtras += parseInt(cols[1].replace(/,/g, "")) || 0;
      }
    }
  });

  return {
    ingresosMes,
    ingresosCorte,
    gastosCostosMes,
    gastosCostosCorte,
    utilidadMes,
    utilidadCorte,
    saldoImpuestos,
    saldoIVA,
    totalCartera,
    totalProveedoresYOtras
  };
}

async function createAnalysis(req, res) {
  try {
    const nit = req.params.nit;
    if (!nit) {
      return res.status(400).json({ success: false, message: "El NIT es obligatorio en la URL." });
    }
    if (!req.file) {
      return res.status(400).json({ success: false, message: "No se ha subido ningún archivo" });
    }
    const content = fs.readFileSync(req.file.path, "utf8");
    const parsedData = parseFinancialTxt(content);
    // Verificar que se hayan extraído valores válidos
    if (
      parsedData.ingresosMes === null ||
      parsedData.ingresosCorte === null
    ) {
      return res.status(400).json({ success: false, message: "No se pudieron extraer datos de ingresos." });
    }
    const analysis = await createAnalysisService(nit, parsedData);
    return res.status(201).json({ success: true, message: "Análisis creado correctamente", analysis });
  } catch (error) {
    console.error("Error en createAnalysis:", error);
    return res.status(500).json({ success: false, message: error.message });
  }
}

async function getAnalysis(req, res) {
  try {
    const nit = req.params.nit;
    if (!nit) {
      return res.status(400).json({ success: false, message: "El NIT es obligatorio." });
    }
    const analysis = await getAnalysisService(nit);
    if (!analysis) {
      return res.status(404).json({ success: false, message: "No se encontró análisis para este NIT" });
    }
    return res.status(200).json({ success: true, analysis });
  } catch (error) {
    console.error("Error en getAnalysis:", error);
    return res.status(500).json({ success: false, message: error.message });
  }
}

module.exports = { createAnalysis, getAnalysis };
