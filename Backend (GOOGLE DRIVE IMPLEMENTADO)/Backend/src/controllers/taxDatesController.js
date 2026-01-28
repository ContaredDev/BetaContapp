// src/controllers/taxDatesController.js
const { getTaxDatesService, getTaxDatesByNitService } = require("../routes/taxDates/getTaxDates");
const { createTaxDatesService } = require("../routes/taxDates/createTaxDates");
const { getRetencionService } = require("../routes/taxDates/getWitholdingTaxDates");
const { getIvaBimestralService } = require("../routes/taxDates/getBimonthlyIVATaxDates");
const { getIvaCuatrimestralService } = require("../routes/taxDates/getQuarterlyIVATaxDates");
const { getNaturalesService } = require("../routes/taxDates/getNaturalPersonTaxDates");
const { getJuridicasService } = require("../routes/taxDates/getLegalPersonTaxDates");
const { getRubService } = require("../routes/taxDates/getRUBTaxDates");
const { getRstBimestralService } = require("../routes/taxDates/getRSTBimonthlyTaxDates");
const { getRstAnualService } = require("../routes/taxDates/getRSTAnualTaxDates");

const XLSX = require("xlsx");
const path = require("path");

// Función para crear los Tax Dates (procesa el Excel, extrae la información, la inserta en la BD)
async function createTaxDates(req, res) {
  try {
    if (!req.file) {
      return res
        .status(400)
        .json({ success: false, message: "No se ha subido ningún archivo" });
    }
    // Lee el archivo Excel (se espera que multer ya lo haya guardado en req.file)
    const workbook = XLSX.readFile(req.file.path);

    // Funciones locales de parsing (puedes separarlas en un helper si lo prefieres)
    const parseRetencionFuente = (workbook) => {
      const sheet = workbook.Sheets["RETENCION_FUENTE"];
      const data = XLSX.utils.sheet_to_json(sheet, { defval: null });
      const result = {};
      data.forEach((row) => {
        const digito = row["ULTIMO DIGITO"];
        result[digito] = {
          enero: row["ENERO"] || null,
          febrero: row["FEBRERO"] || null,
          marzo: row["MARZO"] || null,
          abril: row["ABRIL"] || null,
          mayo: row["MAYO"] || null,
          junio: row["JUNIO"] || null,
          julio: row["JULIO"] || null,
          agosto: row["AGOSTO"] || null,
          septiembre: row["SEPTIEMBRE"] || null,
          octubre: row["OCTUBRE"] || null,
          noviembre: row["NOVIEMBRE"] || null,
          diciembre: row["DICIEMBRE"] || null,
        };
      });
      return result;
    };

    const parseIvaBimestral = (workbook) => {
      const sheet = workbook.Sheets["IVA_BIMESTRAL"];
      const data = XLSX.utils.sheet_to_json(sheet, { defval: null });
      const result = {};
      data.forEach((row) => {
        const digito = row["ULTIMO DIGITO"];
        result[digito] = {
          bimestre1: row["BIMESTRE 1"] || null,
          bimestre2: row["BIMESTRE 2"] || null,
          bimestre3: row["BIMESTRE 3"] || null,
          bimestre4: row["BIMESTRE 4"] || null,
          bimestre5: row["BIMESTRE 5"] || null,
          bimestre6: row["BIMESTRE 6"] || null,
        };
      });
      return result;
    };

    const parseIvaCuatrimestral = (workbook) => {
      const sheet = workbook.Sheets["IVA_CUATRIMESTRAL"];
      const data = XLSX.utils.sheet_to_json(sheet, { defval: null });
      const result = {};
      data.forEach((row) => {
        const digito = row["ULTIMO DIGITO"];
        result[digito] = {
          cuatrimestre1: row["CUATRIMESTRE 1"] || null,
          cuatrimestre2: row["CUATRIMESTRE 2"] || null,
          cuatrimestre3: row["CUATRIMESTRE 3"] || null,
        };
      });
      return result;
    };

    const parseDeclaracionPersonasNaturales = (workbook) => {
      const sheet = workbook.Sheets["DECLARACION_PERSONAS_NATURALES"];
      const data = XLSX.utils.sheet_to_json(sheet, { defval: null });
      const result = {};
      data.forEach((row) => {
        const digito = row["ULTIMOS DIGITOS"];
        result[digito] = {
          fecha_limite: row["FECHA LIMITE"] || null,
        };
      });
      return result;
    };

    const parseDeclaracionPersonasJuridicas = (workbook) => {
      const sheet = workbook.Sheets["DECLARACION_PERSONAS_JURIDICAS"];
      const data = XLSX.utils.sheet_to_json(sheet, { defval: null });
      const result = {};
      data.forEach((row) => {
        const digito = row["ULTIMO DIGITO"];
        result[digito] = {
          fecha_limite_primer_pago: row["FECHA LIMITE PRIMER PAGO"] || null,
          fecha_limite_segundo_pago: row["FECHA LIMITE SEGUNDO PAGO"] || null,
        };
      });
      return result;
    };

    const parseRub = (workbook) => {
      const sheet = workbook.Sheets["RUB"];
      const data = XLSX.utils.sheet_to_json(sheet, { defval: null });
      const fechas = data
        .map((row) => row["FECHA"] || null)
        .filter((fecha) => fecha !== null);
      return fechas;
    };

    const parseRstBimestral = (workbook) => {
      const sheet = workbook.Sheets["RST_BIMESTRAL"];
      if (!sheet) return {};
      const data = XLSX.utils.sheet_to_json(sheet, { defval: null });
      const result = {};
      data.forEach((row) => {
        const digito = row["ULTIMO DIGITO"];
        result[digito] = {
          bimestre1: row["BIMESTRE 1"] || null,
          bimestre2: row["BIMESTRE 2"] || null,
          bimestre3: row["BIMESTRE 3"] || null,
          bimestre4: row["BIMESTRE 4"] || null,
          bimestre5: row["BIMESTRE 5"] || null,
          bimestre6: row["BIMESTRE 6"] || null,
        };
      });
      return result;
    };

    const parseRstAnual = (workbook) => {
      const sheet = workbook.Sheets["RST_ANUAL"];
      if (!sheet) return {};
      const data = XLSX.utils.sheet_to_json(sheet, { defval: null });
      const result = {};
      data.forEach((row) => {
        const rango = row["ULTIMOS DIGITOS"];
        result[rango] = {
          consolidada: row["CONSOLIDADA"] || null,
          iva: row["IVA"] || null,
        };
      });
      return result;
    };

    // Extraer la información de cada hoja
    const retencion_fuente = parseRetencionFuente(workbook);
    const iva_bimestral = parseIvaBimestral(workbook);
    const iva_cuatrimestral = parseIvaCuatrimestral(workbook);
    const declaracion_personas_naturales =
      parseDeclaracionPersonasNaturales(workbook);
    const declaracion_personas_juridicas =
      parseDeclaracionPersonasJuridicas(workbook);
    const rub = parseRub(workbook);
    const rst_bimestral = parseRstBimestral(workbook);
    const rst_anual = parseRstAnual(workbook);

    const ajustarFechas = (obj) => {
      if (obj === null || obj === undefined) return obj;
    
      if (typeof obj === "object") {
        if (Array.isArray(obj)) {
          return obj.map(ajustarFechas); // Si es un array, aplicamos la función a cada elemento
        } else {
          Object.keys(obj).forEach((key) => {
            obj[key] = ajustarFechas(obj[key]); // Aplicar recursivamente a cada clave
          });
          return obj;
        }
      }
    
      if (typeof obj === "number" && obj > 40000) {
        // Sumar 1 día sin cambiar el formato numérico de Excel
        return obj + 1;
      }
    
      return obj; // Devolver sin cambios si no es una fecha
    };

    const jsonFinal = {
      retencion_fuente,
      iva_bimestral,
      iva_cuatrimestral,
      declaracion_personas_naturales,
      declaracion_personas_juridicas,
      rub,
      rst_bimestral,
      rst_anual,
    };

    // Ajustamos fechas en toda la estructura
    const jsonFinalAjustado = ajustarFechas(jsonFinal);

    // Llama al servicio para crear los Tax Dates (insertar en BD)
    await createTaxDatesService(jsonFinalAjustado);

    return res
      .status(200)
      .json({
        success: true,
        message: "Archivo procesado e información guardada correctamente",
        data: jsonFinal,
      });
  } catch (error) {
    console.error("Error en createTaxDates:", error);
    return res.status(500).json({ success: false, message: error.message });
  }
}

// Función para obtener los Tax Dates (reconstruir el JSON a partir de las tablas)
async function getTaxDates(req, res) {
  try {
    const data = await getTaxDatesService();
    return res.status(200).json({ success: true, data });
  } catch (error) {
    console.error("Error en getTaxDates:", error);
    return res.status(500).json({ success: false, message: error.message });
  }
}



async function getRetencion(req, res) {
  try {
    const data = await getRetencionService();
    return res.status(200).json({ success: true, data });
  } catch (error) {
    console.error("Error al obtener retención en la fuente:", error);
    return res.status(500).json({ success: false, message: error.message });
  }
}

async function getIvaBimestral(req, res) {
  try {
    const data = await getIvaBimestralService();
    return res.status(200).json({ success: true, data });
  } catch (error) {
    console.error("Error al obtener IVA Bimestral:", error);
    return res.status(500).json({ success: false, message: error.message });
  }
}

async function getIvaCuatrimestral(req, res) {
  try {
    const data = await getIvaCuatrimestralService();
    return res.status(200).json({ success: true, data });
  } catch (error) {
    console.error("Error al obtener IVA Cuatrimestral:", error);
    return res.status(500).json({ success: false, message: error.message });
  }
}

async function getNaturales(req, res) {
  try {
    const data = await getNaturalesService();
    return res.status(200).json({ success: true, data });
  } catch (error) {
    console.error("Error al obtener fechas de personas naturales:", error);
    return res.status(500).json({ success: false, message: error.message });
  }
}

async function getJuridicas(req, res) {
  try {
    const data = await getJuridicasService();
    return res.status(200).json({ success: true, data });
  } catch (error) {
    console.error("Error al obtener fechas de personas jurídicas:", error);
    return res.status(500).json({ success: false, message: error.message });
  }
}

async function getRub(req, res) {
  try {
    const data = await getRubService();
    return res.status(200).json({ success: true, data });
  } catch (error) {
    console.error("Error al obtener fechas RUB:", error);
    return res.status(500).json({ success: false, message: error.message });
  }
}

async function getRstBimestral(req, res) {
  try {
    const data = await getRstBimestralService();
    return res.status(200).json({ success: true, data });
  } catch (error) {
    console.error("Error al obtener RST Bimestral:", error);
    return res.status(500).json({ success: false, message: error.message });
  }
}

async function getRstAnual(req, res) {
  try {
    const data = await getRstAnualService();
    return res.status(200).json({ success: true, data });
  } catch (error) {
    console.error("Error al obtener RST Anual:", error);
    return res.status(500).json({ success: false, message: error.message });
  }
}


async function getTaxDatesByNit(req, res) {
  try {
    const { nit, rep_digits } = req.query;

    if (!nit) {
      return res.status(400).json({ success: false, message: "El parámetro NIT es requerido" });
    }

    const data = await getTaxDatesByNitService(nit, rep_digits);
    return res.status(200).json({ success: true, data });
  } catch (error) {
    console.error("Error en getTaxDates:", error);
    return res.status(500).json({ success: false, message: error.message });
  }
}

module.exports = {
  createTaxDates,
  getTaxDates,
  getTaxDatesByNit,
  getRetencion,
  getIvaBimestral,
  getIvaCuatrimestral,
  getNaturales,
  getJuridicas,
  getRub,
  getRstBimestral,
  getRstAnual,
};
