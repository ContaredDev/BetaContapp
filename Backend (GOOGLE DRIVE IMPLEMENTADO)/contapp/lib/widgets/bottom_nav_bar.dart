import 'package:flutter/material.dart';
import '../screens/receipt_photo_screen.dart';

class BottomNavBar extends StatelessWidget {
  final int selectedIndex;
  final Function(int) onItemTapped;

  const BottomNavBar({required this.selectedIndex, required this.onItemTapped});

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none, // Permite que el botón flote sobre la barra
      alignment: Alignment.topCenter,
      children: [
        BottomAppBar(
          shape: CircularNotchedRectangle(),
          notchMargin: 6.0, // Espacio entre el botón y la barra
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildNavItem(Icons.home, "Home", 0),
              _buildNavItem(Icons.shopping_cart, "Compras", 1),
              SizedBox(width: 48), // Espacio para el botón flotante
              _buildNavItem(Icons.account_balance, "Finanza", 2),
              _buildNavItem(Icons.calendar_today, "Calendario", 3),
            ],
          ),
        ),
        Positioned(
          top: -25, // Eleva el botón para que sobresalga un poco
          child: FloatingActionButton(
            backgroundColor: Colors.orange,
            shape: CircleBorder(),
            child: Icon(Icons.camera_alt, size: 30, color: Colors.white),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => ReceiptPhotoScreen()),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildNavItem(IconData icon, String label, int index) {
    return IconButton(
      icon: Icon(icon, color: selectedIndex == index ? Colors.orange : Colors.grey),
      onPressed: () => onItemTapped(index),
    );
  }
}
