// src/models/receiptModel.js
const db = require("../config/db");

const ReceiptModel = {
    async findReceiptById(id) {
        const [rows] = await db.query("SELECT * FROM factura WHERE id = ?", [id]);
        return rows[0]; // Retorna la Receipt o undefined si no existe
    },

    async getAllReceipts() {
        const [rows] = await db.query("SELECT * FROM factura");
        return rows;
    },

    async getReceiptsByNitReceptor(nit_receptor) {
        const [rows] = await db.query("SELECT * FROM factura WHERE nit_receptor = ?", [nit_receptor]);
        return rows;
    },

    async createReceipt(nombre_emisor, nit_emisor, descripcion, fecha_compra, valor_total, iva, ica, medio_pago, url, nit_receptor) {
        const [result] = await db.query(
            "INSERT INTO factura (nombre_emisor, nit_emisor, descripcion, fecha_compra, valor_total, iva, ica, medio_pago, url, nit_receptor) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?)",
            [nombre_emisor, nit_emisor, descripcion, fecha_compra, valor_total, iva, ica, medio_pago, url, nit_receptor]
        );
        return result;
    },

    async updateReceipt(id, nombre_emisor, nit_emisor, descripcion, fecha_compra, valor_total, iva, ica, medio_pago, url, nit_receptor) {
        const [result] = await db.query(
            "UPDATE factura SET nombre_emisor = ?, nit_emisor = ?, descripcion = ?, fecha_compra = ?, valor_total = ?, iva = ?, ica = ?, medio_pago = ?, url = ?, nit_receptor = ? WHERE id = ?",
            [nombre_emisor, nit_emisor, descripcion, fecha_compra, valor_total, iva, ica, medio_pago, url, nit_receptor, id]
        );
        return result;
    },

    async deleteReceipt(id) {
        const [result] = await db.query("DELETE FROM factura WHERE id = ?", [id]);
        return result;
    }
};

module.exports = ReceiptModel;