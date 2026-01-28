import 'package:flutter/material.dart';
import 'payment_list_screen.dart';
import 'payment_form_screen.dart';

class PurchaseScreen extends StatelessWidget {
  final Function(int) onNavigate; // ✅ Recibe la función de navegación

  PurchaseScreen({required this.onNavigate});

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
        appBar: AppBar(title: Text('Pagos')),
        body: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                'Pagos',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: 20),
              _buildCard(context, Icons.list, 'Administrar pagos', () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => PaymentListScreen()),
                );
              }),
              SizedBox(height: 16),
              _buildCard(context, Icons.camera_alt, 'Subir un pago realizado',
                  () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => PaymentFormScreen()),
                );
              }),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCard(
      BuildContext context, IconData icon, String title, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Card(
        elevation: 4,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
          child: Row(
            children: [
              Icon(icon, size: 40, color: Colors.blue),
              SizedBox(width: 20),
              Expanded(
                child: Text(title,
                    style:
                        TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
