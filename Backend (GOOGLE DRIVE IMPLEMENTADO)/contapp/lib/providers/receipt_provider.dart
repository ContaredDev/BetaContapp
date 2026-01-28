import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class ReceiptProvider extends ChangeNotifier {
  List<Map<String, dynamic>> _receipts = [];
  List<Map<String, dynamic>> get receipts => _receipts;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  Future<void> fetchReceiptsByNIT() async {
    _isLoading = true;
    notifyListeners();

    final prefs = await SharedPreferences.getInstance();
    final nit = prefs.getString('nit');

    if (nit == null) {
      _isLoading = false;
      notifyListeners();
      throw Exception("NIT no disponible en almacenamiento local.");
    }

    final url = Uri.parse("http://localhost:5000/api/receipt/by-nit?nit=$nit");

    try {
      final response = await http.get(url);

      final responseData = jsonDecode(response.body);
      if (response.statusCode == 200 && responseData['success']) {
        _receipts = List<Map<String, dynamic>>.from(responseData['data']);
        print("🧾 Facturas cargadas: ${_receipts.length}");
      } else {
        throw Exception("Error al obtener las facturas.");
      }
    } catch (e) {
      print("❌ Error al obtener facturas: $e");
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<bool> createReceiptWithPhotoUrl(String url) async {
    final prefs = await SharedPreferences.getInstance();
    final nit = prefs.getString('nit') ?? '111111111'; // fallback

    final body = {
      "nombre_emisor": "Empresa de prueba",
      "nit_emisor":
          "900${DateTime.now().millisecondsSinceEpoch.toString().substring(8)}",
      "descripcion": "Factura subida con imagen",
      "fecha_compra": DateTime.now().toIso8601String(),
      "valor_total": (1000 + (1000 * (DateTime.now().second))).toString(),
      "iva": "190.00",
      "ica": "50.00",
      "medio_pago": "Desconocido",
      "url": url,
      "nit_receptor": nit
    };

    try {
      final response = await http.post(
        Uri.parse("http://localhost:5000/api/receipt/create"),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode(body),
      );

      final data = jsonDecode(response.body);
      return response.statusCode == 201 && data["success"] == true;
    } catch (e) {
      print("❌ Error al crear factura: $e");
      return false;
    }
  }
}
