import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:country_picker/country_picker.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import '../providers/constants.dart';
import '../providers/auth_provider.dart';

class RegisterScreen extends StatefulWidget {
  @override
  RegisterScreenState createState() => RegisterScreenState();
}

class RegisterScreenState extends State<RegisterScreen> {
  final _nitController = TextEditingController();
  final _razonSocialController = TextEditingController();
  final _emailController = TextEditingController();
  final _idRepresentanteController = TextEditingController();
  final _nombreRepresentanteController = TextEditingController();
  final _apellidosRepresentanteController = TextEditingController();
  final _numeroCelularController = TextEditingController();

  final List<String> idTypes = ["CC", "CE", "PPT"];
  String? _selectedIdType;
  Country _selectedCountry = Country(
    phoneCode: '57',
    countryCode: 'CO',
    e164Sc: 0,
    geographic: true,
    level: 1,
    name: 'Colombia',
    example: 'Colombia',
    displayName: 'Colombia',
    displayNameNoCountryCode: 'Colombia',
    e164Key: '',
  );

  bool _isLoading = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _selectedIdType = idTypes[0];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.orange[100],
      body: Column(
        children: [
          // 🟧 Fondo y logo (fijo, sin scroll)
          Container(
            height: 250,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [Colors.orange, Colors.deepOrange],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
            ),
            child: Center(
              child: Image.asset(
                'assets/images/Logo-Contared-Sin-Fondo.png',
                height: 100,
              ),
            ),
          ),

          // 👇 Espacio entre logo y formulario
          SizedBox(
              height:
                  10), // 👈 Ajustado para que no esté ni muy lejos ni muy pegado

          // 📄 Formulario scrolleable, compacto y centrado
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: Column(
                children: [
                  Center(
                    child: ConstrainedBox(
                      constraints: BoxConstraints(maxWidth: 360),
                      child: Container(
                        padding: const EdgeInsets.fromLTRB(24, 32, 24, 32),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(30),
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                _tabButton("Iniciar Sesión", false),
                                _tabButton("Registrarse", true),
                              ],
                            ),
                            SizedBox(height: 16),
                            Text(
                              'Bienvenido a Contared',
                              style: TextStyle(
                                  fontSize: 20, fontWeight: FontWeight.bold),
                            ),
                            SizedBox(height: 24),
                            _buildTextField(
                                _razonSocialController, 'Razón Social'),
                            _buildTextField(
                                _nitController, 'NIT', TextInputType.number),
                            _buildTextField(_nombreRepresentanteController,
                                'Nombre del Representante'),
                            _buildTextField(_apellidosRepresentanteController,
                                'Apellidos del Representante'),
                            _buildDropdownIdType(),
                            _buildTextField(
                                _idRepresentanteController,
                                'Identificación del Representante',
                                TextInputType.number),
                            _buildTextField(_emailController, 'Email',
                                TextInputType.emailAddress),
                            _buildCountryPicker(),
                            _buildTextField(_numeroCelularController,
                                'Número Celular', TextInputType.phone),
                            if (_errorMessage != null)
                              Padding(
                                padding: const EdgeInsets.only(top: 8),
                                child: Text(
                                  _errorMessage!,
                                  style: TextStyle(color: Colors.red),
                                ),
                              ),
                            SizedBox(height: 20),
                            _isLoading
                                ? CircularProgressIndicator()
                                : ElevatedButton(
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: Colors.orange,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(50),
                                      ),
                                      padding: EdgeInsets.symmetric(
                                          horizontal: 60, vertical: 16),
                                    ),
                                    onPressed: _register,
                                    child: Text(
                                      'Registrarse',
                                      style: TextStyle(
                                          fontSize: 16, color: Colors.white),
                                    ),
                                  ),
                            TextButton(
                              onPressed: () async {
                                final url = Uri.parse(WHATSAPP_CONTACT_LINK);
                                if (await canLaunchUrl(url)) {
                                  await launchUrl(url,
                                      mode: LaunchMode.externalApplication);
                                }
                              },
                              child: Text('Contáctanos'),
                            ),

                            SizedBox(height: 24), // espacio interno
                          ],
                        ),
                      ),
                    ),
                  ),

                  // 👇 Espacio adicional fuera del formulario (al final del scroll)
                  SizedBox(height: 40),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTextField(TextEditingController controller, String label,
      [TextInputType type = TextInputType.text]) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: TextField(
        controller: controller,
        keyboardType: type,
        decoration: InputDecoration(
          labelText: label,
          border: OutlineInputBorder(),
        ),
      ),
    );
  }

  Widget _buildDropdownIdType() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: DropdownButtonFormField<String>(
        decoration: InputDecoration(
          labelText: 'Tipo de identificación del Representante',
          border: OutlineInputBorder(),
        ),
        value: _selectedIdType,
        items: idTypes.map((type) {
          return DropdownMenuItem(
            value: type,
            child: Text(type),
          );
        }).toList(),
        onChanged: (value) {
          setState(() => _selectedIdType = value);
        },
      ),
    );
  }

  Widget _buildCountryPicker() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: InkWell(
        onTap: () {
          showCountryPicker(
            context: context,
            showPhoneCode: true,
            onSelect: (Country country) {
              setState(() => _selectedCountry = country);
            },
          );
        },
        child: Container(
          decoration: BoxDecoration(
            border: Border.all(color: Colors.grey),
            borderRadius: BorderRadius.circular(4),
          ),
          padding: EdgeInsets.symmetric(horizontal: 12, vertical: 16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                  "${_selectedCountry.flagEmoji} +${_selectedCountry.phoneCode}"),
              Icon(Icons.arrow_drop_down),
            ],
          ),
        ),
      ),
    );
  }

  void _register() async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    final nit = _nitController.text.trim();
    final email = _emailController.text.trim();
    final id = _idRepresentanteController.text.trim();
    final nombre = _nombreRepresentanteController.text.trim();
    final apellidos = _apellidosRepresentanteController.text.trim();
    final celular = _numeroCelularController.text.trim();

    if (!RegExp(r'^\d{9}$').hasMatch(nit)) {
      return _showError("El NIT debe tener exactamente 9 números.");
    }

    if (!RegExp(r'^[^@]+@[^@]+\.[^@]+').hasMatch(email)) {
      return _showError("Ingrese un email válido.");
    }

    if (_selectedIdType == 'CC') {
      if (!RegExp(r'^\d{8,10}$').hasMatch(id)) {
        return _showError(
            "La identificación CC debe tener entre 8 y 10 dígitos.");
      }
    } else {
      if (!RegExp(r'^\d{6}$').hasMatch(id)) {
        return _showError(
            "La identificación $_selectedIdType debe tener 6 dígitos");
      }
    }

    if (!RegExp(r"^[a-zA-ZáéíóúÁÉÍÓÚñÑ\s]+$").hasMatch(nombre)) {
      return _showError("El nombre solo debe contener letras.");
    }

    if (!RegExp(r"^[a-zA-ZáéíóúÁÉÍÓÚñÑ\s]+$").hasMatch(apellidos)) {
      return _showError("El apellido solo debe contener letras.");
    }

    if (!RegExp(r'^\d{7,10}$').hasMatch(celular)) {
      return _showError("Número celular inválido.");
    }

    final numeroCompleto = "+${_selectedCountry.phoneCode}$celular";

    try {
      await authProvider.register(
        nit: nit,
        razonSocial: _razonSocialController.text,
        email: email,
        idRepresentante: id,
        tipoIdRepresentante: _selectedIdType!,
        nombreRepresentante: nombre,
        apellidosRepresentante: apellidos,
        numeroCelular: numeroCompleto,
        suplente: false,
      );

      if (!mounted) return;

      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: Text("¡Pronto nos contactaremos contigo!"),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                "En poco tiempo nuestro equipo se pondrá en contacto contigo para ofrecerte una solución a tu medida.",
                textAlign: TextAlign.center,
              ),
              SizedBox(height: 16),
              ElevatedButton.icon(
                icon: FaIcon(FontAwesomeIcons.whatsapp, color: Colors.white),
                label: Text("Contáctanos"),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Color(0xFF25D366),
                ),
                onPressed: () async {
                  final url = Uri.parse(WHATSAPP_CONTACT_LINK);
                  if (await canLaunchUrl(url)) {
                    await launchUrl(url, mode: LaunchMode.externalApplication);
                  }
                },
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                Navigator.pushReplacementNamed(context, '/login');
              },
              child: Text("Cerrar"),
            ),
          ],
        ),
      );
    } catch (e) {
      _showError(e.toString());
    }

    setState(() => _isLoading = false);
  }

  void _showError(String msg) {
    setState(() {
      _isLoading = false;
      _errorMessage = msg;
    });
  }

  Widget _tabButton(String text, bool isSelected) {
    return Expanded(
      child: GestureDetector(
        onTap: () {
          if (text == "Iniciar Sesión") {
            Navigator.pushReplacementNamed(context, '/login');
          }
        },
        child: AnimatedContainer(
          duration: Duration(milliseconds: 200),
          height: 40,
          margin: EdgeInsets.symmetric(horizontal: 2),
          decoration: BoxDecoration(
            color: isSelected ? Colors.orange : Colors.grey[300],
            borderRadius: BorderRadius.circular(20),
          ),
          child: Center(
            child: Text(
              text,
              style: TextStyle(
                color: isSelected ? Colors.white : Colors.black54,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
