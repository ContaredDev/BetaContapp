import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../providers/jwt_provider.dart';
import '../providers/profile_provider.dart';

class ProfileScreen extends StatefulWidget {
  @override
  _ProfileScreenState createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  bool _isInitialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    if (!_isInitialized) {
      final jwtProvider = Provider.of<JwtProvider>(context, listen: false);
      final profileProvider =
          Provider.of<ProfileProvider>(context, listen: false);

      if (jwtProvider.nit != null) {
        profileProvider.fetchCompanyData(jwtProvider.nit!);
      }

      _isInitialized = true;
    }
  }

  @override
  Widget build(BuildContext context) {
    final profileProvider = Provider.of<ProfileProvider>(context);
    final companyData = profileProvider.companyData;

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
        appBar: AppBar(title: Text('Perfil')),
        body: profileProvider.isLoading
            ? Center(child: CircularProgressIndicator())
            : companyData == null
                ? Center(child: Text("No hay datos disponibles"))
                : Padding(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 20, vertical: 10),
                    child: Column(
                      children: [
                        // Ícono del usuario con más separación
                        SizedBox(height: 20),
                        Icon(Icons.account_circle,
                            size: 120, color: Colors.blue),
                        SizedBox(height: 20),

                        // Lista de datos con más espacio
                        Expanded(
                          child: ListView(
                            children: [
                              _buildProfileCard(
                                  "Razón Social", companyData["razon_social"]),
                              _buildProfileCard("NIT", companyData["nit"]),
                              _buildProfileCard("Email Asociado",
                                  companyData["email_asociado"]),
                              _buildProfileCard(
                                  "Teléfono", companyData["telefono"]),
                              _buildProfileCard(
                                  "Dirección", companyData["direccion"]),
                              _buildProfileCard("CIIU", companyData["ciiu"]),
                            ],
                          ),
                        ),

                        // Botón de cerrar sesión con más margen inferior
                        SizedBox(height: 20),
                        ElevatedButton.icon(
                          icon: Icon(Icons.logout),
                          label: Text('Cerrar sesión'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.redAccent,
                            padding: EdgeInsets.symmetric(
                                horizontal: 30, vertical: 14),
                            textStyle: TextStyle(fontSize: 18),
                          ),
                          onPressed: () {
                            _logout(context);
                          },
                        ),
                        SizedBox(height: 20),
                      ],
                    ),
                  ),
      ),
    );
  }

  // Función para cerrar sesión y eliminar el JWT
  void _logout(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    authProvider.logout();
    Navigator.pushReplacementNamed(context, '/login');
  }

  // Widget para mostrar la información en tarjetas con mejor diseño
  Widget _buildProfileCard(String title, String value) {
    return Card(
      elevation: 3,
      margin: EdgeInsets.symmetric(vertical: 8),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.grey[700]),
            ),
            SizedBox(height: 5),
            Text(
              value.isNotEmpty ? value : "No disponible",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w500),
            ),
          ],
        ),
      ),
    );
  }
}
