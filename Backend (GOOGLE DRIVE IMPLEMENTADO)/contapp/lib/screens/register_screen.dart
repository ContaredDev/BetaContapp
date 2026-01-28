import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';

class RegisterScreen extends StatefulWidget {
  @override
  RegisterScreenState createState() => RegisterScreenState();
}

class RegisterScreenState extends State<RegisterScreen> {
  final _nitController = TextEditingController();
  final _razonSocialController = TextEditingController();
  final _emailController = TextEditingController();
  // Campo para el id (número de identificación) del representante
  final _idRepresentanteController = TextEditingController();
  final _nombreRepresentanteController = TextEditingController();
  final _apellidosRepresentanteController = TextEditingController();
  final _numeroCelularController = TextEditingController();

  // Opciones de identificación para el representante
  final List<String> idTypes = [
    "(CC) Cédula de ciudadanía",
    "(CE) Cédula de extranjería",
    "(PPT) Permiso protección temporal"
  ];
  String? _selectedIdType;

  bool _isLoading = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _selectedIdType = idTypes[0]; // Valor por defecto
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Registro de Empresa')),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _buildTextField(_nitController, 'NIT'),
              _buildTextField(_razonSocialController, 'Razón Social'),
              _buildTextField(_emailController, 'Email', TextInputType.emailAddress),
              // Dropdown para seleccionar el tipo de identificación del representante
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8.0),
                child: DropdownButtonFormField<String>(
                  decoration: const InputDecoration(
                    labelText: 'Tipo de identificación del Representante',
                    border: OutlineInputBorder(),
                  ),
                  value: _selectedIdType,
                  items: idTypes
                      .map((type) => DropdownMenuItem<String>(
                            value: type,
                            child: Text(type),
                          ))
                      .toList(),
                  onChanged: (value) {
                    setState(() {
                      _selectedIdType = value;
                    });
                  },
                ),
              ),
              // Campo para el número de identificación (id) del representante
              _buildTextField(_idRepresentanteController, 'Identificación del Representante'),
              _buildTextField(_nombreRepresentanteController, 'Nombre del Representante'),
              _buildTextField(_apellidosRepresentanteController, 'Apellidos del Representante'),
              _buildTextField(_numeroCelularController, 'Número Celular', TextInputType.phone),
              if (_errorMessage != null)
                Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Text(
                    _errorMessage!,
                    style: const TextStyle(color: Colors.red),
                  ),
                ),
              const SizedBox(height: 20),
              _isLoading
                  ? const CircularProgressIndicator()
                  : ElevatedButton(
                      onPressed: _register,
                      child: const Text('Registrar Empresa'),
                    ),
              TextButton(
                onPressed: () {
                  Navigator.pushReplacementNamed(context, '/login');
                },
                child: const Text('¿Ya tienes una cuenta? Iniciar sesión'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTextField(TextEditingController controller, String label,
      [TextInputType type = TextInputType.text]) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: TextField(
        controller: controller,
        decoration: InputDecoration(labelText: label, border: const OutlineInputBorder()),
        keyboardType: type,
      ),
    );
  }

  void _register() async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    // Extraer y validar datos del formulario
    final email = _emailController.text.trim();
    final idRep = _idRepresentanteController.text.trim();
    final celular = _numeroCelularController.text.trim();
    final nitText = _nitController.text.trim();

    // Validar email
    final emailRegex = RegExp(r'^[^@]+@[^@]+\.[^@]+');
    if (!emailRegex.hasMatch(email)) {
      setState(() {
        _errorMessage = "El email debe ser válido.";
        _isLoading = false;
      });
      return;
    }

    // Validar NIT: solo números y exactamente 9 dígitos
    final nitRegex = RegExp(r'^\d{9}$');
    if (!nitRegex.hasMatch(nitText)) {
      setState(() {
        _errorMessage = "El NIT debe contener únicamente números y tener exactamente 9 dígitos.";
        _isLoading = false;
      });
      return;
    }

    // Validar celular: solo números y exactamente 10 dígitos
    final celularRegex = RegExp(r'^\d{10}$');
    if (!celularRegex.hasMatch(celular)) {
      setState(() {
        _errorMessage = "El número celular debe contener únicamente números y tener exactamente 10 dígitos.";
        _isLoading = false;
      });
      return;
    }

    // Convertir a mayúsculas donde corresponda
    final nit = nitText;
    final razonSocial = _razonSocialController.text;
    final emailUpper = email;
    final idRepresentante = idRep; // El número de identificación
    final tipoIdRepresentante = _selectedIdType ?? "";
    final nombreRepresentante = _nombreRepresentanteController.text;
    final apellidosRepresentante = _apellidosRepresentanteController.text;
    final numeroCelular = celular;
    final suplente = false;

    try {
      await authProvider.register(
        nit: nit,
        razonSocial: razonSocial,
        email: emailUpper,
        idRepresentante: idRepresentante,
        tipoIdRepresentante: tipoIdRepresentante,
        nombreRepresentante: nombreRepresentante,
        apellidosRepresentante: apellidosRepresentante,
        numeroCelular: numeroCelular,
        suplente: suplente,
      );

      if (mounted && context.mounted) {
        Navigator.pushReplacementNamed(context, '/login');
      }
    } catch (error) {
      if (mounted) {
        setState(() {
          _errorMessage = error.toString();
          _isLoading = false;
        });
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }
}
