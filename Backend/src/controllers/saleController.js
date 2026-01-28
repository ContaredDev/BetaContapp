const xlsx = require("xlsx");
const fs = require("fs");
const dayjs = require("dayjs");
const customParseFormat = require("dayjs/plugin/customParseFormat");
const VentaModel = require("../models/saleModel");

dayjs.extend(customParseFormat);

async function createVenta(req, res) {
  try {
    const nit = req.params.nit;
    if (!req.file) {
      return res.status(400).json({ success: false, message: "Archivo no encontrado" });
    }

    // Leer archivo Excel
    const workbook = xlsx.readFile(req.file.path);
    const sheet = workbook.Sheets[workbook.SheetNames[0]];

    // Saltar las 7 primeras filas (empezar en la fila 8 como header)
    const data = xlsx.utils.sheet_to_json(sheet, {
      range: 7,
      raw: false,
      defval: ""
    });

    const semanas = [0, 0, 0, 0];

    data.forEach((row) => {
      const fechaRaw = row["Fecha elaboración"];
      const totalRaw = row["Total"];

      if (!fechaRaw || !totalRaw) return;

      // Usamos dayjs para interpretar fechas en formato DD/MM/YYYY
      const fecha = dayjs(fechaRaw, "DD/MM/YYYY");
      if (!fecha.isValid()) return;

      const total = parseFloat(totalRaw.toString().replace(/,/g, "")) || 0;
      const day = fecha.date();

      if (day >= 1 && day <= 7) semanas[0] += total;
      else if (day >= 8 && day <= 15) semanas[1] += total;
      else if (day >= 16 && day <= 23) semanas[2] += total;
      else semanas[3] += total;
    });

    const [s1, s2, s3, s4] = semanas;
    const venta = await VentaModel.createVenta(nit, s1, s2, s3, s4);

    return res.status(201).json({ success: true, venta });
  } catch (err) {
    console.error("Error en createVenta:", err);
    return res.status(500).json({ success: false, message: err.message });
  }
}

async function getVenta(req, res) {
  try {
    const nit = req.params.nit;
    const venta = await VentaModel.getVentaByNit(nit);

    if (!venta) {
      return res.status(404).json({ success: false, message: "No hay ventas registradas para este NIT" });
    }

    return res.status(200).json({ success: true, venta });
  } catch (err) {
    console.error("Error en getVenta:", err);
    return res.status(500).json({ success: false, message: err.message });
  }
}

module.exports = { createVenta, getVenta };
