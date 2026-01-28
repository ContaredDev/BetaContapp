import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/payment_provider.dart';
import '../widgets/bottom_nav_bar.dart';
import '../screens/main_screen.dart';
import 'package:intl/intl.dart';

class PaymentFormScreen extends StatefulWidget {
  @override
  _PaymentFormScreenState createState() => _PaymentFormScreenState();
}

class _PaymentFormScreenState extends State<PaymentFormScreen> {
  final _formKey = GlobalKey<FormState>();

  String? _nombreTercero;
  String? _categoria;
  String? _formaPago;
  double? _valor;
  DateTime _fecha = DateTime.now();
  String? _descripcion;
  String? _customCategoria;

  final _categorias = [
    'Servicios Públicos',
    'Prestación Servicios Contratados a Terceros',
    'Aseo',
    'Papelería',
    'Restaurante',
    'Parqueadero',
    'Nómina',
    'Otro'
  ];

  final _formasPago = [
    'Caja - Efectivo',
    'Préstamo Socio',
    'Transferencia Bancaria',
    'Nequi - Daviplata'
  ];

  bool get _categoriaEsOtro => _categoria == "Otro";

  Future<void> _pickFecha() async {
    final now = DateTime.now();
    final firstDay = DateTime(now.year, now.month, 1);
    final picked = await showDatePicker(
      context: context,
      initialDate: _fecha,
      firstDate: firstDay,
      lastDate: now,
    );
    if (picked != null) {
      setState(() => _fecha = picked);
    }
  }

  Future<void> _submitForm(BuildContext context) async {
    if (!_formKey.currentState!.validate()) return;

    _formKey.currentState!.save();

    final categoriaFinal =
        _categoria == "Otro" ? _customCategoria ?? "Otro" : _categoria!;

    final provider = Provider.of<PaymentProvider>(context, listen: false);
    final success = await provider.createPayment(
      nombreTercero: _nombreTercero!,
      categoria: categoriaFinal,
      formaPago: _formaPago!,
      valor: _valor!,
      fecha: _fecha,
      descripcion: _descripcion,
    );

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
          content: Text(
              success ? "✅ Pago registrado" : "❌ Error al registrar el pago")),
    );

    if (success) Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Registrar Pago")),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              TextFormField(
                decoration: InputDecoration(labelText: "Nombre del tercero"),
                validator: (value) =>
                    value == null || value.isEmpty ? "Campo obligatorio" : null,
                onSaved: (value) => _nombreTercero = value,
              ),
              SizedBox(height: 10),
              ListTile(
                contentPadding: EdgeInsets.zero,
                title:
                    Text("Fecha: ${DateFormat('dd/MM/yyyy').format(_fecha)}"),
                trailing: Icon(Icons.calendar_today),
                onTap: _pickFecha,
              ),
              SizedBox(height: 10),
              DropdownButtonFormField<String>(
                decoration: InputDecoration(labelText: "Categoría"),
                value: _categoria,
                items: _categorias
                    .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                    .toList(),
                onChanged: (value) {
                  setState(() {
                    _categoria = value;
                    if (value != "Otro") _customCategoria = null;
                  });
                },
                validator: (value) =>
                    value == null ? "Seleccione una categoría" : null,
              ),
              if (_categoriaEsOtro)
                TextFormField(
                  maxLength: 100,
                  decoration:
                      InputDecoration(labelText: "Especifique la categoría"),
                  onChanged: (value) => _customCategoria = value,
                ),
              SizedBox(height: 10),
              DropdownButtonFormField<String>(
                decoration: InputDecoration(labelText: "Forma de pago"),
                items: _formasPago
                    .map((f) => DropdownMenuItem(value: f, child: Text(f)))
                    .toList(),
                onChanged: (value) => _formaPago = value,
                validator: (value) =>
                    value == null ? "Seleccione una forma de pago" : null,
              ),
              SizedBox(height: 10),
              TextFormField(
                decoration: InputDecoration(labelText: "Valor"),
                keyboardType: TextInputType.numberWithOptions(decimal: true),
                validator: (value) {
                  final parsed = double.tryParse(value ?? '');
                  if (parsed == null || parsed <= 0) {
                    return "Ingrese un valor válido";
                  }
                  return null;
                },
                onSaved: (value) => _valor = double.parse(value!),
              ),
              SizedBox(height: 10),
              TextFormField(
                maxLength: 500,
                decoration:
                    InputDecoration(labelText: "Descripción (opcional)"),
                onChanged: (value) => _descripcion = value,
              ),
              SizedBox(height: 20),
              ElevatedButton.icon(
                icon: Icon(Icons.save),
                label: Text("Guardar pago"),
                onPressed: () => _submitForm(context),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: BottomNavBar(
        selectedIndex: 4,
        onItemTapped: (int index) {
          final mainScreenState =
              context.findAncestorStateOfType<MainScreenState>();
          if (mainScreenState != null) {
            mainScreenState.changeScreen(index);
          } else {
            Navigator.pushReplacementNamed(context, '/main');
          }
        },
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.orange,
        shape: CircleBorder(),
        child: Icon(Icons.camera_alt, size: 30, color: Colors.white),
        onPressed: () {
          Navigator.pushNamed(context, '/main');
        },
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
    );
  }
}
