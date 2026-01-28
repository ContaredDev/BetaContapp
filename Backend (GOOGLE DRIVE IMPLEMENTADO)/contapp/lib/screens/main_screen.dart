import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../widgets/bottom_nav_bar.dart';
import 'home_screen.dart';
import 'purchase_screen.dart';
import 'finance_screen.dart';
import 'calendar_screen.dart';
import 'profile_screen.dart';
import 'receipt_photo_screen.dart';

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
        return PurchaseScreen(onNavigate: changeScreen); // ✅ Ahora pasa `onNavigate`
      case 2:
        return FinanceScreen();
      case 3:
        return CalendarScreen();
      case 4:
        return ReceiptPhotoScreen();
      default:
        return HomeScreen();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        titleSpacing: 0,
        leading: Padding(
          padding: EdgeInsets.only(left: 10),
          child: IconButton(
            icon: Icon(Icons.person, size: 30, color: Colors.black),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => ProfileScreen()),
              );
            },
          ),
        ),
        title: GestureDetector(
          onTap: () => changeScreen(0), // Regresa a HomeScreen
          child: Image.asset('assets/images/flutter_logo.png', height: 40),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: Icon(Icons.logout, color: Colors.black),
            onPressed: () {
              Provider.of<AuthProvider>(context, listen: false).logout();
              Navigator.pushReplacementNamed(context, '/login');
            },
          ),
        ],
      ),
      body: _getScreen(_selectedIndex),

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
