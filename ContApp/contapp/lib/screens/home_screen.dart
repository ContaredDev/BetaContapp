import 'package:flutter/material.dart';
import 'main_screen.dart';

class HomeScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: HomeContent(),
    );
  }
}

// Widget HomeContent con navegación a las pantallas respectivas
class HomeContent extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // 🧾 Texto de bienvenida
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text("Bienvenido", style: TextStyle(fontSize: 18)),
              Text("Empresa X",
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              SizedBox(height: 8),
              Text("¿Qué quieres revisar hoy?",
                  style: TextStyle(fontSize: 14, color: Colors.black87)),
              SizedBox(height: 16),
            ],
          ),
        ),

        // 📱 Tarjetas con navegación
        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(left: 12, right: 12),
            child: GridView.count(
              padding: EdgeInsets.zero, // 👈 sin padding en absoluto
              physics: ClampingScrollPhysics(), // 👈 evita rebote

              crossAxisCount: 2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 1.1,
              children: [
                _customCard(
                    context, Icons.attach_money, "Mis Ventas", Colors.green, 1),
                _customCard(
                    context, Icons.shopping_cart, "Mis Compras", Colors.red, 4),
                _customCard(context, Icons.account_balance_wallet,
                    "Mis Finanzas", Colors.orange, 2),
                _customCard(context, Icons.calendar_month, "Calendario",
                    Colors.blue, 3),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _customCard(BuildContext context, IconData icon, String title,
      Color color, int index) {
    return GestureDetector(
      onTap: () {
        final mainScreenState =
            context.findAncestorStateOfType<MainScreenState>();
        if (mainScreenState != null) {
          mainScreenState.changeScreen(index);
        }
      },
      child: Container(
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(12),
        ),
        padding: EdgeInsets.all(12),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 30, color: Colors.white),
            SizedBox(height: 8),
            Text(
              title,
              style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 14),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
