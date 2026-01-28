const fs = require("fs"); // ✅ Importa el módulo de sistema de archivos
const path = require("path"); // ✅ También si usás `path.extname`
const multer = require("multer");
const express = require("express");
const { getAllReceipts, getReceiptsByNit, createReceipt, updateReceipt, deleteReceipt, uploadPhotoToDrive } = require("../../controllers/receiptController");
const { check, validationResult } = require("express-validator");

const router = express.Router();

router.post(
    "/create",
    [
        check("valor_total", "El valor total es obligatorio.").notEmpty(),
        check("nombre_emisor", "El nombre del emisor es obligatorio.").notEmpty(),
        check("nit_emisor", "El NIT del emisor es obligatorio.").notEmpty(),
        check("fecha_compra", "La fecha de compra es obligatoria.").notEmpty(),
        check("nit_receptor", "El NIT del receptor es obligatorio.").notEmpty(),
    ],
    async (req, res) => {
        const errors = validationResult(req);
        if (!errors.isEmpty()) {
            return res.status(400).json({ success: false, errors: errors.array() });
        }
        return createReceipt(req, res);
    }
);

const storage = multer.diskStorage({
    destination: (req, file, cb) => {
      const dir = "../../uploads";
      if (!fs.existsSync(dir)) fs.mkdirSync(dir);
      cb(null, dir);
    },
    filename: (req, file, cb) => {
      cb(null, `receipt-${Date.now()}${path.extname(file.originalname)}`);
    },
  });
  const upload = multer({ storage });  

router.get("/all", getAllReceipts);
router.get("/by-nit", getReceiptsByNit); // 👈 Nuevo endpoint
router.put("/:id", updateReceipt);
router.delete("/:id", deleteReceipt);
router.post("/upload-photo", upload.single("photo"), uploadPhotoToDrive);

module.exports = router;
