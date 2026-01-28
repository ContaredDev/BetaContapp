const {
  getAllReceiptsService,
  getReceiptsByNitReceptor,
} = require("../routes/receipt/getReceipt");
const createReceiptService = require("../routes/receipt/createReceipt");
const updateReceiptService = require("../routes/receipt/updateReceipt");
const deleteReceiptService = require("../routes/receipt/deleteReceipt");
const path = require("path");
const fs = require("fs");
const { google } = require("googleapis");
require("dotenv").config();

const auth = new google.auth.GoogleAuth({
  keyFile: path.resolve(__dirname, "../../" + process.env.GOOGLE_KEYFILE_PATH),
  scopes: ["https://www.googleapis.com/auth/drive.file"],
});

async function getAllReceipts(req, res) {
  try {
    const receipts = await getAllReceiptsService();
    return res.status(200).json({ success: true, data: receipts });
  } catch (error) {
    return res
      .status(500)
      .json({ success: false, message: "Error obteniendo facturas." });
  }
}

async function getReceiptsByNit(req, res) {
  try {
    const { nit } = req.query;
    if (!nit) {
      return res
        .status(400)
        .json({ success: false, message: "El NIT es obligatorio." });
    }

    const receipts = await getReceiptsByNitReceptor(nit);
    return res.status(200).json({ success: true, data: receipts });
  } catch (error) {
    return res.status(500).json({ success: false, message: error.message });
  }
}

async function createReceipt(req, res) {
  try {
    const {
      nombre_emisor,
      nit_emisor,
      descripcion,
      fecha_compra,
      valor_total,
      iva,
      ica,
      medio_pago,
      url,
      nit_receptor,
    } = req.body;

    await createReceiptService(
      nombre_emisor,
      nit_emisor,
      descripcion,
      fecha_compra,
      valor_total,
      iva,
      ica,
      medio_pago,
      url,
      nit_receptor
    );

    return res
      .status(201)
      .json({ success: true, message: "Factura creada exitosamente." });
  } catch (error) {
    return res.status(400).json({ success: false, message: error.message });
  }
}

async function updateReceipt(req, res) {
  try {
    const { id } = req.params;
    const {
      nombre_emisor,
      nit_emisor,
      descripcion,
      fecha_compra,
      valor_total,
      iva,
      ica,
      medio_pago,
      url,
      nit_receptor,
    } = req.body;

    await updateReceiptService(
      id,
      nombre_emisor,
      nit_emisor,
      descripcion,
      fecha_compra,
      valor_total,
      iva,
      ica,
      medio_pago,
      url,
      nit_receptor
    );

    return res
      .status(200)
      .json({ success: true, message: "Factura actualizada correctamente." });
  } catch (error) {
    return res.status(400).json({ success: false, message: error.message });
  }
}

async function deleteReceipt(req, res) {
  try {
    const { id } = req.params;

    await deleteReceiptService(id);
    return res
      .status(200)
      .json({ success: true, message: "Factura eliminada correctamente." });
  } catch (error) {
    return res.status(400).json({ success: false, message: error.message });
  }
}

async function uploadPhotoToDrive(req, res) {
  if (!req.file) {
    console.error("⚠️ No se recibió ningún archivo en la solicitud.");
    return res
      .status(400)
      .json({ success: false, message: "No se recibió archivo." });
  }

  const filePath = req.file.path;
  const fileName = req.file.filename;

  try {
    const authClient = await auth.getClient();
    const drive = google.drive({ version: "v3", auth: authClient });

    const fileMetadata = {
      name: fileName,
      parents: [process.env.GOOGLE_DRIVE_FOLDER_ID],
    };

    const media = {
      mimeType: "image/jpeg",
      body: fs.createReadStream(filePath),
    };

    const result = await drive.files.create({
      resource: fileMetadata,
      media,
      fields: "id",
    });

    const fileId = result.data.id;

    await drive.permissions.create({
      fileId,
      requestBody: {
        role: "reader",
        type: "anyone",
      },
    });

    const publicUrl = `https://drive.google.com/uc?id=${fileId}`;
    console.log("🌍 Archivo subido a Drive:", publicUrl);

    fs.unlinkSync(filePath);

    return res.status(200).json({ success: true, url: publicUrl });
  } catch (error) {
    console.error("❌ Error al subir a Drive:", error.message);
    return res.status(500).json({ success: false, message: error.message });
  }
}

module.exports = {
  getAllReceipts,
  getReceiptsByNit,
  createReceipt,
  updateReceipt,
  deleteReceipt,
  uploadPhotoToDrive, // 👈 lo exportamos
};
