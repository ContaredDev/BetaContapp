import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/auth_provider.dart';
import 'providers/jwt_provider.dart';
import 'providers/finance_provider.dart';
import 'providers/profile_provider.dart';
import 'providers/calendar_provider.dart';
import 'providers/payment_provider.dart';
import 'providers/sale_provider.dart';
import 'screens/login_screen.dart';
import 'screens/register_screen.dart';
import 'screens/main_screen.dart';

void main() {
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (context) => AuthProvider()),
        ChangeNotifierProvider(create: (context) => JwtProvider()),
        ChangeNotifierProvider(create: (context) => FinanceProvider()),
        ChangeNotifierProvider(create: (context) => ProfileProvider()),
        ChangeNotifierProvider(create: (_) => CalendarProvider()),
        ChangeNotifierProvider(create: (_) => PaymentProvider()),
        ChangeNotifierProvider(create: (_) => SalesProvider()), // 👈 nuevo
      ],
      child: MaterialApp(
        title: 'Contapp',
        theme: ThemeData(
          useMaterial3: true,
          colorScheme: ColorScheme.fromSeed(seedColor: Colors.orange),
        ),
        initialRoute: '/login',
        onGenerateRoute:
            _generateRoute, // ✅ Usa esta función para rutas dinámicas
      ),
    );
  }

  Route<dynamic> _generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case '/login':
        return MaterialPageRoute(builder: (_) => LoginScreen());
      case '/register':
        return MaterialPageRoute(builder: (_) => RegisterScreen());
      case '/main':
        return MaterialPageRoute(builder: (_) => MainScreen());
      default:
        return MaterialPageRoute(
            builder: (_) => MainScreen()); // 👈 en vez del 404
    }
  }
}
