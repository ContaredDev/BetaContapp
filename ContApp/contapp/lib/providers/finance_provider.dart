import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import './constants.dart';

class FinanceProvider with ChangeNotifier {
  Map<String, dynamic>? _financeData;
  Map<String, dynamic>? _monthlyFinanceData; // Nueva variable para la data adicional
  bool _isLoading = false;

  Map<String, dynamic>? get financeData => _financeData;
  Map<String, dynamic>? get monthlyFinanceData => _monthlyFinanceData; // Getter para la nueva data
  bool get isLoading => _isLoading;

  Future<void> fetchFinanceData(String nit) async {
    _isLoading = true;
    notifyListeners();

    final url = Uri.parse("$API_BASE_URL/api/analysis/get/$nit");

    try {
      final response = await http.get(url);

      if (response.statusCode == 200) {
        final data = json.decode(response.body);

        // 📢 Imprimir toda la respuesta de la API en la consola
        print("📢 Respuesta completa de la API:");
        print(jsonEncode(data));

        if (data["success"] == true) {
          final analysis = data["analysis"];

          _financeData = {
            "nit": analysis["nit"],
            "ingresosMes": (analysis["ingresosMes"] as num).toDouble(),
            "ingresosCorte": (analysis["ingresosCorte"] as num).toDouble(),
            "gastosCostosMes": (analysis["gastosCostosMes"] as num).toDouble(),
            "gastosCostosCorte": (analysis["gastosCostosCorte"] as num).toDouble(),
            "utilidadMes": (analysis["utilidadMes"] as num).toDouble(),
            "utilidadCorte": (analysis["utilidadCorte"] as num).toDouble(),
            "saldoImpuestos": (analysis["saldoImpuestos"] as num).toDouble(),
            "saldoIVA": (analysis["saldoIVA"] as num).toDouble(),
            "totalCartera": (analysis["totalCartera"] as num).toDouble(),
            "totalProveedoresYOtras": (analysis["totalProveedoresYOtras"] as num).toDouble(),
            "created_at": analysis["created_at"],
          };

          // Nueva variable con la data solicitada
          _monthlyFinanceData = {
            "ingresosMes": (analysis["ingresosMes"] as num).toDouble(),
            "gastosCostosMes": (analysis["gastosCostosMes"] as num).toDouble(),
            "utilidadMes": (analysis["utilidadMes"] as num).toDouble(),
          };

          // 📢 Imprimir valores desglosados en consola
          print("📢 Datos extraídos:");
          _financeData!.forEach((key, value) {
            print("$key: $value");
          });
          print("📢 Data nueva extraída:");
          _monthlyFinanceData!.forEach((key, value) {
            print("$key: $value");
          });
        } else {
          print("⚠️ Error en la API: ${data['message']}");
          _financeData = null;
          _monthlyFinanceData = null;
        }
      } else {
        print("❌ Error en la petición: ${response.statusCode}");
        _financeData = null;
        _monthlyFinanceData = null;
      }
    } catch (error) {
      print("❌ Error en fetchFinanceData: $error");
      _financeData = null;
      _monthlyFinanceData = null;
    }

    _isLoading = false;
    notifyListeners();
  }
}
