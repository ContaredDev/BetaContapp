import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import './constants.dart';
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class SalesProvider extends ChangeNotifier {
  Map<String, dynamic>? _venta;
  bool _isLoading = false;

  Map<String, dynamic>? get data => _venta;
  bool get isLoading => _isLoading;

  List<Map<String, dynamic>> get semanas => [
        {
          "label": "Semana 1",
          "valor": (_venta?['semana1'] as num?)?.toDouble() ?? 0.0
        },
        {
          "label": "Semana 2",
          "valor": (_venta?['semana2'] as num?)?.toDouble() ?? 0.0
        },
        {
          "label": "Semana 3",
          "valor": (_venta?['semana3'] as num?)?.toDouble() ?? 0.0
        },
        {
          "label": "Semana 4",
          "valor": (_venta?['semana4'] as num?)?.toDouble() ?? 0.0
        },
      ];

  double get total => semanas.fold(0.0, (sum, semana) => sum + semana['valor']);

  Future<void> fetchSales() async {
    _isLoading = true;
    notifyListeners();

    final prefs = await SharedPreferences.getInstance();
    final nit = prefs.getString('nit');

    if (nit == null) {
      print("❌ NIT no encontrado en local storage.");
      _isLoading = false;
      notifyListeners();
      return;
    }

    print("📤 Consultando ventas para NIT: $nit");

    try {
      final url = Uri.parse("$API_BASE_URL/api/sale/get/$nit");
      final response = await http.get(url);

      print("📥 Respuesta del backend: ${response.body}");

      if (response.statusCode == 200) {
        final result = jsonDecode(response.body);
        _venta = result['venta'];
        print("✅ Datos de ventas cargados: $_venta");
      } else {
        print("⚠️ Error en el GET /venta: ${response.statusCode}");
        _venta = null;
      }
    } catch (e) {
      print("❌ Error cargando ventas: $e");
      _venta = null;
    }

    _isLoading = false;
    notifyListeners();
  }
}
