// src/models/taxDatesModel.js
const db = require("../config/db");

const TaxDatesModel = {
  async clearTables() {
    // Se truncan todas las tablas involucradas
    await db.query("TRUNCATE TABLE retencion_fuente");
    await db.query("TRUNCATE TABLE iva_bimestral");
    await db.query("TRUNCATE TABLE iva_cuatrimestral");
    await db.query("TRUNCATE TABLE declaracion_personas_naturales");
    await db.query("TRUNCATE TABLE declaracion_personas_juridicas");
    await db.query("TRUNCATE TABLE rub");
    await db.query("TRUNCATE TABLE rst_bimestral");
    await db.query("TRUNCATE TABLE rst_anual");
  },

  async createTaxDates(jsonFinal) {
    // Primero se limpia la información anterior
    await this.clearTables();

    // Inserción en retencion_fuente
    for (const [digito, meses] of Object.entries(jsonFinal.retencion_fuente)) {
      await db.query(
        `INSERT INTO retencion_fuente (ultimo_digito, enero, febrero, marzo, abril, mayo, junio, julio, agosto, septiembre, octubre, noviembre, diciembre)
         VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)`,
        [
          parseInt(digito),
          meses.enero,
          meses.febrero,
          meses.marzo,
          meses.abril,
          meses.mayo,
          meses.junio,
          meses.julio,
          meses.agosto,
          meses.septiembre,
          meses.octubre,
          meses.noviembre,
          meses.diciembre,
        ]
      );
    }

    // Inserción en iva_bimestral
    for (const [digito, bimestres] of Object.entries(jsonFinal.iva_bimestral)) {
      await db.query(
        `INSERT INTO iva_bimestral (ultimo_digito, bimestre1, bimestre2, bimestre3, bimestre4, bimestre5, bimestre6)
         VALUES (?, ?, ?, ?, ?, ?, ?)`,
        [
          parseInt(digito),
          bimestres.bimestre1,
          bimestres.bimestre2,
          bimestres.bimestre3,
          bimestres.bimestre4,
          bimestres.bimestre5,
          bimestres.bimestre6,
        ]
      );
    }

    // Inserción en iva_cuatrimestral
    for (const [digito, cuatrimestres] of Object.entries(
      jsonFinal.iva_cuatrimestral
    )) {
      await db.query(
        `INSERT INTO iva_cuatrimestral (ultimo_digito, cuatrimestre1, cuatrimestre2, cuatrimestre3)
         VALUES (?, ?, ?, ?)`,
        [
          parseInt(digito),
          cuatrimestres.cuatrimestre1,
          cuatrimestres.cuatrimestre2,
          cuatrimestres.cuatrimestre3,
        ]
      );
    }

    // Inserción en declaracion_personas_naturales
    for (const [rango, info] of Object.entries(
      jsonFinal.declaracion_personas_naturales
    )) {
      await db.query(
        `INSERT INTO declaracion_personas_naturales (digitos_rango, fecha_limite)
         VALUES (?, ?)`,
        [rango, info.fecha_limite]
      );
    }

    // Inserción en declaracion_personas_juridicas
    for (const [digito, info] of Object.entries(
      jsonFinal.declaracion_personas_juridicas
    )) {
      await db.query(
        `INSERT INTO declaracion_personas_juridicas (ultimo_digito, fecha_limite_primer_pago, fecha_limite_segundo_pago)
         VALUES (?, ?, ?)`,
        [
          parseInt(digito),
          info.fecha_limite_primer_pago,
          info.fecha_limite_segundo_pago,
        ]
      );
    }

    // Inserción en rub: cada fecha en una fila
    for (const fecha of jsonFinal.rub) {
      await db.query(`INSERT INTO rub (fecha) VALUES (?)`, [fecha]);
    }

    for (const [digito, bimestres] of Object.entries(
      jsonFinal.rst_bimestral || {}
    )) {
      await db.query(
        `INSERT INTO rst_bimestral (ultimo_digito, bimestre1, bimestre2, bimestre3, bimestre4, bimestre5, bimestre6)
         VALUES (?, ?, ?, ?, ?, ?, ?)`,
        [
          parseInt(digito),
          bimestres.bimestre1,
          bimestres.bimestre2,
          bimestres.bimestre3,
          bimestres.bimestre4,
          bimestres.bimestre5,
          bimestres.bimestre6,
        ]
      );
    }

    for (const [rango, info] of Object.entries(jsonFinal.rst_anual || {})) {
      await db.query(
        `INSERT INTO rst_anual (digitos_rango, consolidada_anual, iva_anual)
         VALUES (?, ?, ?)`,
        [rango, info.consolidada, info.iva]
      );
    }

    return true;
  },

  // 🚀 Consultas individuales (para nuevos servicios separados)

  async getRetencionFuente() {
    const [rows] = await db.query("SELECT * FROM retencion_fuente");
    const result = {};
    rows.forEach((row) => {
      result[row.ultimo_digito] = {
        enero: row.enero,
        febrero: row.febrero,
        marzo: row.marzo,
        abril: row.abril,
        mayo: row.mayo,
        junio: row.junio,
        julio: row.julio,
        agosto: row.agosto,
        septiembre: row.septiembre,
        octubre: row.octubre,
        noviembre: row.noviembre,
        diciembre: row.diciembre,
      };
    });
    return result;
  },

  async getIvaBimestral() {
    const [rows] = await db.query("SELECT * FROM iva_bimestral");
    const result = {};
    rows.forEach((row) => {
      result[row.ultimo_digito] = {
        bimestre1: row.bimestre1,
        bimestre2: row.bimestre2,
        bimestre3: row.bimestre3,
        bimestre4: row.bimestre4,
        bimestre5: row.bimestre5,
        bimestre6: row.bimestre6,
      };
    });
    return result;
  },

  async getIvaCuatrimestral() {
    const [rows] = await db.query("SELECT * FROM iva_cuatrimestral");
    const result = {};
    rows.forEach((row) => {
      result[row.ultimo_digito] = {
        cuatrimestre1: row.cuatrimestre1,
        cuatrimestre2: row.cuatrimestre2,
        cuatrimestre3: row.cuatrimestre3,
      };
    });
    return result;
  },

  async getDeclaracionNaturales() {
    const [rows] = await db.query(
      "SELECT * FROM declaracion_personas_naturales"
    );
    const result = {};
    rows.forEach((row) => {
      result[row.digitos_rango] = {
        fecha_limite: row.fecha_limite,
      };
    });
    return result;
  },

  async getDeclaracionJuridicas() {
    const [rows] = await db.query(
      "SELECT * FROM declaracion_personas_juridicas"
    );
    const result = {};
    rows.forEach((row) => {
      result[row.ultimo_digito] = {
        fecha_limite_primer_pago: row.fecha_limite_primer_pago,
        fecha_limite_segundo_pago: row.fecha_limite_segundo_pago,
      };
    });
    return result;
  },

  async getRub() {
    const [rows] = await db.query("SELECT * FROM rub");
    return rows.map((row) => row.fecha);
  },

  async getRstBimestral() {
    const [rows] = await db.query("SELECT * FROM rst_bimestral");
    const result = {};
    rows.forEach((row) => {
      result[row.ultimo_digito] = {
        bimestre1: row.bimestre1,
        bimestre2: row.bimestre2,
        bimestre3: row.bimestre3,
        bimestre4: row.bimestre4,
        bimestre5: row.bimestre5,
        bimestre6: row.bimestre6,
      };
    });
    return result;
  },

  async getRstAnual() {
    const [rows] = await db.query("SELECT * FROM rst_anual");
    const result = {};
    rows.forEach((row) => {
      result[row.digitos_rango] = {
        consolidada: row.consolidada_anual,
        iva: row.iva_anual,
      };
    });
    return result;
  },

  // Servicio combinado original (usado por /api/tax/data)
  async getTaxDates() {
    return {
      retencion_fuente: await this.getRetencionFuente(),
      iva_bimestral: await this.getIvaBimestral(),
      iva_cuatrimestral: await this.getIvaCuatrimestral(),
      declaracion_personas_naturales: await this.getDeclaracionNaturales(),
      declaracion_personas_juridicas: await this.getDeclaracionJuridicas(),
      rub: await this.getRub(),
      rst_bimestral: await this.getRstBimestral(),
      rst_anual: await this.getRstAnual(),
    };
  },

  async getTaxDatesByLastDigit(lastDigit, repDigits) {
    const [retencionRows] = await db.query(
      "SELECT * FROM retencion_fuente WHERE ultimo_digito = ?",
      [lastDigit]
    );
    const [bimestralRows] = await db.query(
      "SELECT * FROM iva_bimestral WHERE ultimo_digito = ?",
      [lastDigit]
    );
    const [cuatrimestralRows] = await db.query(
      "SELECT * FROM iva_cuatrimestral WHERE ultimo_digito = ?",
      [lastDigit]
    );
    const [juridicasRows] = await db.query(
      "SELECT * FROM declaracion_personas_juridicas WHERE ultimo_digito = ?",
      [lastDigit]
    );
    const [rubRows] = await db.query("SELECT * FROM rub");
    const [rstbimestralRows] = await db.query(
      "SELECT * FROM rst_bimestral WHERE ultimo_digito = ?",
      [lastDigit]
    );
    const [rstAnualRows] = await db.query("SELECT * FROM rst_anual");
    const [allNaturalesRows] = await db.query(
      "SELECT * FROM declaracion_personas_naturales"
    );

    const retencion_fuente = {};
    retencionRows.forEach((row) => {
      retencion_fuente[row.ultimo_digito] = {
        enero: row.enero,
        febrero: row.febrero,
        marzo: row.marzo,
        abril: row.abril,
        mayo: row.mayo,
        junio: row.junio,
        julio: row.julio,
        agosto: row.agosto,
        septiembre: row.septiembre,
        octubre: row.octubre,
        noviembre: row.noviembre,
        diciembre: row.diciembre,
      };
    });

    const iva_bimestral = {};
    bimestralRows.forEach((row) => {
      iva_bimestral[row.ultimo_digito] = {
        bimestre1: row.bimestre1,
        bimestre2: row.bimestre2,
        bimestre3: row.bimestre3,
        bimestre4: row.bimestre4,
        bimestre5: row.bimestre5,
        bimestre6: row.bimestre6,
      };
    });

    const iva_cuatrimestral = {};
    cuatrimestralRows.forEach((row) => {
      iva_cuatrimestral[row.ultimo_digito] = {
        cuatrimestre1: row.cuatrimestre1,
        cuatrimestre2: row.cuatrimestre2,
        cuatrimestre3: row.cuatrimestre3,
      };
    });

    const declaracion_personas_juridicas = {};
    juridicasRows.forEach((row) => {
      declaracion_personas_juridicas[row.ultimo_digito] = {
        fecha_limite_primer_pago: row.fecha_limite_primer_pago,
        fecha_limite_segundo_pago: row.fecha_limite_segundo_pago,
      };
    });

    // Filtrar personas naturales SOLO si se envía repDigits
    let naturalesRows = [];
    if (repDigits) {
      naturalesRows = allNaturalesRows.filter((row) => {
        const [min, max] = row.digitos_rango
          .replace(/\s/g, "")
          .split("-")
          .map(Number);
        const digits = parseInt(repDigits);
        return min <= max
          ? digits >= min && digits <= max
          : digits >= min || digits <= max;
      });
    }

    const declaracion_personas_naturales = {};
    naturalesRows.forEach((row) => {
      declaracion_personas_naturales[row.digitos_rango] = {
        fecha_limite: row.fecha_limite,
      };
    });

    const rub = rubRows.map((row) => row.fecha);

    const rst_bimestral = {};
    rstbimestralRows.forEach((row) => {
      rst_bimestral[row.ultimo_digito] = {
        bimestre1: row.bimestre1,
        bimestre2: row.bimestre2,
        bimestre3: row.bimestre3,
        bimestre4: row.bimestre4,
        bimestre5: row.bimestre5,
        bimestre6: row.bimestre6,
      };
    });

    const rst_anual_rows = rstAnualRows.filter((row) => {
      const [min, max] = row.digitos_rango.split(" - ").map((d) => parseInt(d));
      const digito = parseInt(lastDigit);
      return min <= max
        ? digito >= min && digito <= max
        : digito >= min || digito <= max;
    });

    return {
      retencion_fuente,
      iva_bimestral,
      iva_cuatrimestral,
      declaracion_personas_juridicas,
      ...(repDigits ? { declaracion_personas_naturales } : {}),
      rub,
      rst_bimestral,
      rst_anual_rows,
    };
  },
};

module.exports = TaxDatesModel;
