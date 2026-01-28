import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../widgets/bottom_nav_bar.dart';
import 'home_screen.dart';
import 'sale_screen.dart';
import 'finance_screen.dart';
import 'calendar_screen.dart';
import 'profile_screen.dart';
import 'purchase_screen.dart';

class MainScreen extends StatefulWidget {
  @override
  MainScreenState createState() => MainScreenState();
}

class MainScreenState extends State<MainScreen> {
  int _selectedIndex = 0;

  void changeScreen(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  Widget _getScreen(int index) {
    switch (index) {
      case 1:
        return SalesScreen();
      case 2:
        return FinanceScreen();
      case 3:
        return CalendarScreen();
      case 4:
        return PurchaseScreen(onNavigate: changeScreen);
      default:
        return HomeScreen();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Column(
        children: [
          // 🟧 Banda negra visual (reemplazo del AppBar)
          Container(
            padding: EdgeInsets.only(top: 20, left: 16, right: 16, bottom: 20),
            decoration: BoxDecoration(
              color: Colors.black,
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(40),
                bottomRight: Radius.circular(40),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // 👤 Botón perfil
                IconButton(
                  icon: Icon(Icons.person, color: Colors.white),
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => ProfileScreen()),
                    );
                  },
                ),

                // 🟡 Logo (tap para ir a Home)
                GestureDetector(
                  onTap: () => changeScreen(0),
                  child: Column(
                    children: [
                      Image.asset('assets/images/Logo-Contared-Sin-Fondo.png',
                          height: 50),
                      SizedBox(height: 2),
                      Text("CONTARED",
                          style: TextStyle(color: Colors.white, fontSize: 12)),
                    ],
                  ),
                ),

                // 🚪 Botón logout
                IconButton(
                  icon: Icon(Icons.logout, color: Colors.white),
                  onPressed: () {
                    Provider.of<AuthProvider>(context, listen: false).logout();
                    Navigator.pushReplacementNamed(context, '/login');
                  },
                ),
              ],
            ),
          ),

          // 📱 Pantalla activa
          Expanded(child: _getScreen(_selectedIndex)),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.orange,
        shape: CircleBorder(),
        child: Icon(Icons.camera_alt, size: 30, color: Colors.white),
        onPressed: () => changeScreen(4),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      bottomNavigationBar: BottomNavBar(
        selectedIndex: _selectedIndex,
        onItemTapped: changeScreen,
      ),
    );
  }
}
