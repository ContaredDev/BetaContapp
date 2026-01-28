import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import './constants.dart';

class ProfileProvider extends ChangeNotifier {
  Map<String, dynamic>? companyData;
  bool isLoading = false;

  Future<void> fetchCompanyData(String nit) async {
    isLoading = true;
    notifyListeners();

    final url = Uri.parse("$API_BASE_URL/api/company/by-nit?nit=$nit");

    try {
      final response = await http.get(url);
      final Map<String, dynamic> responseData = json.decode(response.body);

      if (responseData["success"] == true &&
          responseData["companies"] != null &&
          responseData["companies"].isNotEmpty) {
        companyData = responseData["companies"][0];
      } else {
        companyData = null;
      }
    } catch (error) {
      print("Error al obtener los datos del perfil: $error");
      companyData = null;
    }

    isLoading = false;
    notifyListeners();
  }
}
