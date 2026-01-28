import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import './constants.dart';

class CalendarProvider with ChangeNotifier {
  Map<String, dynamic>? _calendarData;
  Map<String, Map<DateTime, List<String>>> _groupedEvents = {};
  bool _isLoading = false;

  Map<String, dynamic>? get calendarData => _calendarData;
  Map<String, Map<DateTime, List<String>>> get groupedEvents => _groupedEvents;
  bool get isLoading => _isLoading;

  Future<void> fetchCalendarData(String nit, String repDigits) async {
    _isLoading = true;
    notifyListeners();

    final url = Uri.parse(
        "$API_BASE_URL/api/tax/by-nit?nit=$nit&rep_digits=$repDigits");

    try {
      final response = await http.get(url);
      final data = json.decode(response.body);

      if (response.statusCode == 200 && data['success'] == true) {
        _calendarData = data['data'];
        _groupedEvents.clear();

        print("✅ NIT usado: $nit");
        print("✅ Últimos dígitos del representante: $repDigits");

        final map = _calendarData!;

        void add(String type, int? serial, String label) {
          if (serial != null && serial > 40000) {
            final dateRaw = excelSerialToDate(serial);
            final date = DateTime(
                dateRaw.year, dateRaw.month, dateRaw.day); // 👈 Normalizamos
            _groupedEvents.putIfAbsent(type, () => {});
            _groupedEvents[type]!.putIfAbsent(date, () => []).add(label);
          }
        }

        map["retencion_fuente"]?.forEach((_, value) {
          value.forEach((month, serial) => add("Retención", serial, month));
        });

        map["iva_bimestral"]?.forEach((_, value) {
          value.forEach((bim, serial) => add("IVA Bimestral", serial, bim));
        });

        map["iva_cuatrimestral"]?.forEach((_, value) {
          value.forEach(
              (cuat, serial) => add("IVA Cuatrimestral", serial, cuat));
        });

        map["declaracion_personas_juridicas"]?.forEach((_, value) {
          add("PJ", value["fecha_limite_primer_pago"], "Primer Pago");
          add("PJ", value["fecha_limite_segundo_pago"], "Segundo Pago");
        });

        map["declaracion_personas_naturales"]?.forEach((range, val) {
          add("Persona Natural", val["fecha_limite"], "Rango: $range");
        });

        if (map["rub"] != null) {
          for (var serial in map["rub"]) {
            add("RUB", serial, "RUB");
          }
        }

        map["rst_bimestral"]?.forEach((_, value) {
          value.forEach((bim, serial) => add("RST Bimestral", serial, bim));
        });

        for (var row in map["rst_anual_rows"] ?? []) {
          add("RST Anual", row["consolidada_anual"], "Consolidada");
          add("RST Anual", row["iva_anual"], "IVA");
        }

        print("📅 Fechas procesadas:");
        _groupedEvents.forEach((type, dates) {
          print("🔸 $type:");
          dates.forEach((date, labels) {
            print("  🗓️ ${date.toLocal()}: ${labels.join(', ')}");
          });
        });
      } else {
        _calendarData = null;
        _groupedEvents.clear();
      }
    } catch (e) {
      print("❌ Error al obtener calendario: $e");
      _calendarData = null;
      _groupedEvents.clear();
    }

    _isLoading = false;
    notifyListeners();
  }

  DateTime excelSerialToDate(int serial) {
    return DateTime(1900).add(Duration(days: serial - 2));
  }
}
