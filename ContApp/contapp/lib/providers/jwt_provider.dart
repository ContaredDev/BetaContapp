import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import './constants.dart';
import 'package:shared_preferences/shared_preferences.dart';

class JwtProvider extends ChangeNotifier {
  String? _nit;
  Map<String, dynamic>? _representative;
  String? _repLastTwoDigits;

  String? get nit => _nit;
  Map<String, dynamic>? get representative => _representative;
  String? get repLastTwoDigits => _repLastTwoDigits;

  Future<void> fetchNIT(String email) async {
    final url = Uri.parse("$API_BASE_URL/api/user/$email");

    try {
      final response = await http.get(
        url,
        headers: {"Content-Type": "application/json"},
      );

      final responseData = jsonDecode(response.body);

      if (response.statusCode == 200 && responseData["success"]) {
        _nit = responseData["user"]["nit"];
        notifyListeners();

        // Guardar el NIT
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString("nit", _nit!);

        print("✅ NIT recibido: $_nit");

        // Obtener y guardar representante
        await fetchRepresentativeByNIT(_nit!);

      } else {
        throw Exception("Error al obtener el NIT.");
      }
    } catch (error) {
      throw Exception("Error de conexión al obtener NIT: $error");
    }
  }

  Future<void> fetchRepresentativeByNIT(String nit) async {
    final url = Uri.parse("$API_BASE_URL/api/representative/by-nit?nit=$nit");

    try {
      final response = await http.get(url);
      final responseData = jsonDecode(response.body);

      if (response.statusCode == 200 && responseData["success"]) {
        final reps = responseData["representatives"] as List<dynamic>;

        final mainRep = reps.firstWhere(
          (rep) => rep["suplente"] == "false",
          orElse: () => null,
        );

        if (mainRep != null) {
          _representative = mainRep;

          final repId = mainRep["id"]?.toString() ?? "";
          final lastTwoDigits = repId.length >= 2 ? repId.substring(repId.length - 2) : "";

          _repLastTwoDigits = lastTwoDigits;

          // Guardar en local
          final prefs = await SharedPreferences.getInstance();
          await prefs.setString("rep_last_digits", _repLastTwoDigits!);

          print("👤 Representante titular: ${mainRep['nombres']} ${mainRep['apellidos']} ${mainRep['id']} ➡️ Últimos 2 dígitos: $_repLastTwoDigits");
        } else {
          print("⚠️ No se encontró representante titular.");
          _representative = null;
          _repLastTwoDigits = null;
        }

        notifyListeners();
      } else {
        throw Exception("Error al obtener representantes.");
      }
    } catch (error) {
      print("❌ Error al obtener representante legal: $error");
      _representative = null;
      _repLastTwoDigits = null;
      notifyListeners();
    }
  }

  Future<void> loadStoredNIT() async {
    final prefs = await SharedPreferences.getInstance();
    _nit = prefs.getString("nit");
    _repLastTwoDigits = prefs.getString("rep_last_digits");
    notifyListeners();
  }

  void clearNIT() async {
    _nit = null;
    _representative = null;
    _repLastTwoDigits = null;
    notifyListeners();

    final prefs = await SharedPreferences.getInstance();
    await prefs.remove("nit");
    await prefs.remove("rep_last_digits");
  }
}
