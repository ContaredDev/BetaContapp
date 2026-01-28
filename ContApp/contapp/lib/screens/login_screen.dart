import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../providers/jwt_provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../providers/constants.dart';

class LoginScreen extends StatefulWidget {
  @override
  LoginScreenState createState() => LoginScreenState();
}

class LoginScreenState extends State<LoginScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isLoading = false;
  String? _errorMessage;
  bool _isLoginTabSelected = true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.orange[100],
      body: Stack(
        children: [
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
          Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Container(
                margin: EdgeInsets.only(top: 100),
                padding: EdgeInsets.symmetric(horizontal: 24, vertical: 32),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(30),
                ),
                width: 350,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Tabs estilo botón
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        _tabButton("Iniciar Sesión", _isLoginTabSelected),
                        _tabButton("Registrarse", !_isLoginTabSelected),
                      ],
                    ),

                    SizedBox(height: 16),
                    Text(
                      'Bienvenido a Contared',
                      style:
                          TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                    ),
                    SizedBox(height: 24),
                    _buildTextField(_emailController, 'Usuario',
                        TextInputType.emailAddress),
                    _buildTextField(_passwordController, 'Contraseña',
                        TextInputType.visiblePassword,
                        obscureText: true),

                    if (_errorMessage != null)
                      Padding(
                        padding: const EdgeInsets.all(8.0),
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
                                  horizontal: 80, vertical: 16),
                            ),
                            onPressed: _login,
                            child: Text('Ingresar',
                                style: TextStyle(
                                  fontSize: 16,
                                  color: Colors.white,
                                )),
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
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _tabButton(String text, bool isSelected) {
    return Expanded(
      child: GestureDetector(
        onTap: () {
          if (text == "Iniciar Sesión") {
            setState(() {
              _isLoginTabSelected = true;
            });

            // Aquí podrías agregar una pequeña animación si quieres
            // por ejemplo un feedback visual o haptic
          } else {
            Navigator.pushReplacementNamed(context, '/register');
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

  Widget _buildTextField(
      TextEditingController controller, String label, TextInputType type,
      {bool obscureText = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: TextField(
        controller: controller,
        decoration: InputDecoration(
          labelText: label,
          labelStyle: TextStyle(color: Colors.grey),
          border: UnderlineInputBorder(),
        ),
        keyboardType: type,
        obscureText: obscureText,
      ),
    );
  }

  void _login() async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final jwtProvider = Provider.of<JwtProvider>(context, listen: false);
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      await authProvider.login(
        email: _emailController.text.trim(),
        password: _passwordController.text.trim(),
      );

      await jwtProvider.fetchNIT(_emailController.text.trim());

      if (mounted && context.mounted) {
        Navigator.pushReplacementNamed(context, '/main');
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
