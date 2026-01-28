import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import './constants.dart';
import 'package:shared_preferences/shared_preferences.dart';

class PaymentProvider extends ChangeNotifier {
  List<Map<String, dynamic>> _payments = [];
  List<Map<String, dynamic>> get payments => _payments;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  Future<void> fetchPaymentsByNIT() async {
    _isLoading = true;
    notifyListeners();

    final prefs = await SharedPreferences.getInstance();
    final nit = prefs.getString('nit');

    if (nit == null) {
      _isLoading = false;
      notifyListeners();
      throw Exception("NIT no disponible en almacenamiento local.");
    }

    final url = Uri.parse("$API_BASE_URL/api/payment/by-nit?nit=$nit");

    try {
      final response = await http.get(url);

      final responseData = jsonDecode(response.body);
      if (response.statusCode == 200 && responseData['success']) {
        _payments = List<Map<String, dynamic>>.from(responseData['data']);
        print("💰 Pagos cargados: ${_payments.length}");
      } else {
        throw Exception("Error al obtener los pagos.");
      }
    } catch (e) {
      print("❌ Error al obtener pagos: $e");
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<bool> createPayment({
    required String nombreTercero,
    required String categoria,
    required DateTime fecha,
    required String formaPago,
    required double valor,
    String? descripcion,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final nit = prefs.getString('nit');

    final body = {
      "nombre_tercero": nombreTercero,
      "fecha": fecha.toString().split(' ').first,
      "categoria": categoria,
      "forma_pago": formaPago,
      "valor": valor,
      "descripcion": descripcion ?? "",
      "nit_receptor": nit
    };

    try {
      final response = await http.post(
        Uri.parse("$API_BASE_URL/api/payment/create"),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode(body),
      );

      final data = jsonDecode(response.body);
      return response.statusCode == 201 && data["success"] == true;
    } catch (e) {
      print("❌ Error al crear pago: $e");
      return false;
    }
  }

  /// ✅ NUEVA FUNCIÓN: editar un pago existente
  Future<bool> updatePayment({
    required int id,
    required String nombreTercero,
    required DateTime fecha,
    required String categoria,
    required String formaPago,
    required double valor,
    required String nitReceptor,
    String? descripcion,
  }) async {
    final url = Uri.parse("$API_BASE_URL/api/payment/$id");

    final body = {
      "nombre_tercero": nombreTercero,
      'fecha': fecha.toString().split(' ').first,
      "categoria": categoria,
      "forma_pago": formaPago,
      "valor": valor,
      "descripcion": descripcion ?? "",
      "nit_receptor": nitReceptor,
    };

    try {
      final response = await http.put(
        url,
        headers: {"Content-Type": "application/json"},
        body: jsonEncode(body),
      );

      final data = jsonDecode(response.body);
      if (response.statusCode == 200 && data["success"] == true) {
        print("✅ Pago actualizado correctamente");
        return true;
      } else {
        print("❌ Falló la actualización: ${data['message']}");
        return false;
      }
    } catch (e) {
      print("❌ Error al actualizar pago: $e");
      return false;
    }
  }
}
