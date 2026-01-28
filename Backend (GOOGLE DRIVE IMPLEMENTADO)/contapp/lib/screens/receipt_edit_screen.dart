import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class EditReceiptScreen extends StatefulWidget {
  final Map<String, dynamic> receipt;

  EditReceiptScreen({required this.receipt});

  @override
  _EditReceiptScreenState createState() => _EditReceiptScreenState();
}

class _EditReceiptScreenState extends State<EditReceiptScreen> {
  final _formKey = GlobalKey<FormState>();
  DateTime? _selectedDate;
  String? _selectedPaymentMethod;

  final List<String> _paymentMethods = [
    "Transferencia bancaria",
    "Efectivo",
    "Préstamo Socio",
    "Desconocido"
  ];

  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _selectedDate = DateTime.parse(widget.receipt['fecha_compra']);
    _selectedPaymentMethod = widget.receipt['medio_pago'];
  }

  Future<void> _updateReceipt() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isSaving = true;
    });

    final url = Uri.parse('http://localhost:5000/api/receipt/${widget.receipt['id']}');

    final body = {
      ...widget.receipt,
      'fecha_compra': _selectedDate!.toIso8601String(),
      'medio_pago': _selectedPaymentMethod,
    };

    try {
      final response = await http.put(
        url,
        headers: {"Content-Type": "application/json"},
        body: jsonEncode(body),
      );

      final resData = jsonDecode(response.body);

      if (response.statusCode == 200 && resData['success']) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("✅ Factura actualizada")),
        );
        Navigator.pop(context, true); // Regresa con éxito
      } else {
        throw Exception(resData['message'] ?? 'Error al actualizar');
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("❌ Error: $e")),
      );
    }

    setState(() {
      _isSaving = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Editar Factura")),
      body: _isSaving
          ? Center(child: CircularProgressIndicator())
          : Padding(
              padding: const EdgeInsets.all(16),
              child: Form(
                key: _formKey,
                child: Column(
                  children: [
                    ListTile(
                      title: Text("Fecha de Compra"),
                      subtitle: Text(DateFormat('dd/MM/yyyy').format(_selectedDate!)),
                      trailing: Icon(Icons.calendar_today),
                      onTap: () async {
                        final picked = await showDatePicker(
                          context: context,
                          initialDate: _selectedDate!,
                          firstDate: DateTime(2000),
                          lastDate: DateTime.now(),
                        );
                        if (picked != null) {
                          setState(() {
                            _selectedDate = picked;
                          });
                        }
                      },
                    ),
                    SizedBox(height: 20),
                    DropdownButtonFormField<String>(
                      value: _selectedPaymentMethod,
                      decoration: InputDecoration(
                        labelText: "Medio de Pago",
                        border: OutlineInputBorder(),
                      ),
                      items: _paymentMethods.map((method) {
                        return DropdownMenuItem(
                          value: method,
                          child: Text(method),
                        );
                      }).toList(),
                      onChanged: (value) {
                        setState(() {
                          _selectedPaymentMethod = value;
                        });
                      },
                      validator: (value) =>
                          value == null || value.isEmpty ? 'Seleccione un medio de pago' : null,
                    ),
                    SizedBox(height: 30),
                    ElevatedButton(
                      onPressed: _updateReceipt,
                      child: Text("Guardar cambios"),
                    )
                  ],
                ),
              ),
            ),
    );
  }
}
