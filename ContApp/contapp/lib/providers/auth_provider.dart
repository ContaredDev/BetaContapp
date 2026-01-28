import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import './constants.dart';
import 'package:shared_preferences/shared_preferences.dart';


class AuthProvider extends ChangeNotifier {
  bool _isAuthenticated = false;
  String? _token;

  bool get isAuthenticated => _isAuthenticated;
  String? get token => _token;

  // Función para registrar una empresa y su representante
  Future<void> register({
    required String nit,
    required String razonSocial,
    required String email,
    required String
        idRepresentante, // Número de identificación del representante
    required String
        tipoIdRepresentante, // Tipo de identificación (ej. "(CE) Cédula de extranjería")
    required String nombreRepresentante,
    required String
        apellidosRepresentante, // Nuevo campo: apellidos del representante
    required String numeroCelular,
    required bool suplente,
  }) async {
    final url = Uri.parse(
        "$API_BASE_URL/api/company/create"); // Ajusta la URL según tu backend

    try {
      final response = await http.post(
        url,
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "nit": nit,
          "razon_social": razonSocial,
          "email_asociado": email,
          "id_representante": idRepresentante,
          "tipo_id_representante": tipoIdRepresentante,
          "nombre_representante": nombreRepresentante,
          "apellidos_representante":
              apellidosRepresentante, // Se envía el campo de apellidos
          "numero_celular": numeroCelular,
          "suplente": suplente,
        }),
      );

      // Depuración: imprimir respuesta completa
      print("Respuesta del backend: ${response.body}");

      final responseData = jsonDecode(response.body);

      if (response.statusCode == 201) {
        print("Empresa registrada: ${responseData['company']}");
        _isAuthenticated = false;
        notifyListeners();
      } else {
        throw Exception(responseData["message"] ?? "Error en el registro.");
      }
    } catch (error) {
      print("Error en register: $error");
      throw Exception("Error de conexión: $error");
    }
  }

  // Función para iniciar sesión
  Future<void> login({
    required String email,
    required String password,
  }) async {
    final url = Uri.parse("$API_BASE_URL/api/auth/login");

    try {
      final response = await http.post(
        url,
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({"email": email, "password": password}),
      );

      final responseData = jsonDecode(response.body);

      if (response.statusCode == 200) {
        _token = responseData["token"];
        _isAuthenticated = true;

        print("🔑 Token recibido: $_token"); // ✅ Verificar el token en la consola


        notifyListeners();

        final prefs = await SharedPreferences.getInstance();
        await prefs.setString("token", _token!);
      } else {
        throw Exception(responseData["message"] ?? "Credenciales incorrectas.");
      }
    } catch (error) {
      throw Exception("Error de conexión: $error");
    }
  }

  // Función para cerrar sesión
  void logout() async {
    _isAuthenticated = false;
    _token = null;
    notifyListeners();

    final prefs = await SharedPreferences.getInstance();
    await prefs.remove("token");
  }

  // Función para verificar si hay sesión activa
  Future<void> checkAuthStatus() async {
    final prefs = await SharedPreferences.getInstance();
    _token = prefs.getString("token");

    print("📦 Token almacenado en SharedPreferences: $_token"); // ✅ Verificar en la consola

    _isAuthenticated = _token != null;
    notifyListeners();
  }
}
