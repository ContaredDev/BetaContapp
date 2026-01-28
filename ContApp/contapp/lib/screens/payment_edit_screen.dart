import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/payment_provider.dart';
import 'package:intl/intl.dart';
import '../widgets/bottom_nav_bar.dart';
import 'main_screen.dart';

class PaymentEditScreen extends StatefulWidget {
  final Map<String, dynamic> payment;

  PaymentEditScreen({required this.payment});

  @override
  State<PaymentEditScreen> createState() => _PaymentEditScreenState();
}

class _PaymentEditScreenState extends State<PaymentEditScreen> {
  final _formKey = GlobalKey<FormState>();

  late String _nombreTercero;
  late String _categoria;
  late String _formaPago;
  late double _valor;
  late DateTime _fecha;
  String? _descripcion;

  String? _otraCategoria;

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
    'Nequi - Daviplata',
  ];

  List<String> getCategoriasConOtra() {
    if (!_categorias.contains(_categoria)) {
      return [..._categorias, _categoria];
    }
    return _categorias;
  }

  @override
  void initState() {
    super.initState();
    _nombreTercero = widget.payment['nombre_tercero'];
    _categoria = widget.payment['categoria'];
    _formaPago = widget.payment['forma_pago'];
    _valor = double.tryParse(widget.payment['valor'].toString()) ?? 0.0;
    _fecha = DateTime.parse(widget.payment['fecha']);
    _descripcion = widget.payment['descripcion'];

    // Si es personalizada, preparar el campo
    if (!_categorias.contains(_categoria)) {
      _otraCategoria = _categoria;
      _categoria = 'Otro';
    }
  }

  Future<void> _pickFecha() async {
    final now = DateTime.now();
    final firstDayOfMonth = DateTime(now.year, now.month, 1);
    final today = DateTime(now.year, now.month, now.day);

    final picked = await showDatePicker(
      context: context,
      initialDate: _fecha,
      firstDate: firstDayOfMonth,
      lastDate: today,
    );

    if (picked != null) {
      setState(() => _fecha = picked);
    }
  }

  Future<void> _updatePayment() async {
    if (!_formKey.currentState!.validate()) return;
    _formKey.currentState!.save();

    final provider = Provider.of<PaymentProvider>(context, listen: false);
    final success = await provider.updatePayment(
      id: widget.payment['id'],
      nombreTercero: _nombreTercero,
      fecha: _fecha,
      categoria: _categoria == 'Otro' ? _otraCategoria! : _categoria,
      formaPago: _formaPago,
      valor: _valor,
      nitReceptor: widget.payment['nit_receptor'],
      descripcion: _descripcion,
    );

    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("✅ Pago actualizado")),
      );
      Navigator.pop(context, true);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("❌ Error al actualizar")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvoked: (didPop) {
        if (!didPop) {
          if (Navigator.of(context).canPop()) {
            Navigator.of(context).pop();
          } else {
            Navigator.pushReplacementNamed(context, '/main');
          }
        }
      },
      child: Scaffold(
        appBar: AppBar(title: Text("Editar Pago")),
        body: Padding(
          padding: const EdgeInsets.all(16),
          child: Form(
            key: _formKey,
            child: ListView(
              children: [
                TextFormField(
                  initialValue: _nombreTercero,
                  decoration: InputDecoration(labelText: "Nombre del tercero"),
                  validator: (value) =>
                      value == null || value.isEmpty ? "Campo obligatorio" : null,
                  onSaved: (value) => _nombreTercero = value!,
                ),
                SizedBox(height: 10),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text("Fecha: ${DateFormat('dd/MM/yyyy').format(_fecha)}"),
                  trailing: Icon(Icons.calendar_today),
                  onTap: _pickFecha,
                ),
                SizedBox(height: 10),
                DropdownButtonFormField<String>(
                  value: _categoria,
                  decoration: InputDecoration(labelText: "Categoría"),
                  items: getCategoriasConOtra()
                      .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                      .toList(),
                  onChanged: (value) {
                    setState(() {
                      _categoria = value!;
                      if (_categoria != 'Otro') _otraCategoria = null;
                    });
                  },
                  validator: (value) =>
                      value == null ? "Seleccione una categoría" : null,
                ),
                if (_categoria == 'Otro') ...[
                  SizedBox(height: 10),
                  TextFormField(
                    initialValue: _otraCategoria,
                    decoration: InputDecoration(labelText: "Especifique la categoría"),
                    maxLength: 50,
                    onChanged: (value) => _otraCategoria = value,
                    validator: (value) {
                      if (_categoria == 'Otro' &&
                          (value == null || value.trim().isEmpty)) {
                        return 'Debe especificar la categoría';
                      }
                      return null;
                    },
                  ),
                ],
                SizedBox(height: 10),
                DropdownButtonFormField<String>(
                  value: _formaPago,
                  decoration: InputDecoration(labelText: "Forma de pago"),
                  items: _formasPago
                      .map((f) => DropdownMenuItem(value: f, child: Text(f)))
                      .toList(),
                  onChanged: (value) => setState(() => _formaPago = value!),
                  validator: (value) =>
                      value == null ? "Seleccione una forma de pago" : null,
                ),
                SizedBox(height: 10),
                TextFormField(
                  initialValue: _valor.toString(),
                  decoration: InputDecoration(labelText: "Valor"),
                  keyboardType: TextInputType.numberWithOptions(decimal: true),
                  validator: (value) {
                    if (value == null || value.isEmpty) return "Campo obligatorio";
                    final parsed = double.tryParse(value);
                    if (parsed == null || parsed <= 0) return "Ingrese un valor válido";
                    return null;
                  },
                  onSaved: (value) => _valor = double.parse(value!),
                ),
                SizedBox(height: 10),
                TextFormField(
                  initialValue: _descripcion,
                  decoration: InputDecoration(labelText: "Descripción (opcional)"),
                  maxLength: 500,
                  maxLines: null,
                  onChanged: (value) => _descripcion = value,
                ),
                SizedBox(height: 20),
                ElevatedButton.icon(
                  onPressed: _updatePayment,
                  icon: Icon(Icons.save),
                  label: Text("Guardar cambios"),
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
      ),
    );
  }
}
