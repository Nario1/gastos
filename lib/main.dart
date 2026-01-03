import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'login_screen.dart';
import 'package:intl/date_symbol_data_local.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    // Inicialización de Firebase
    await initializeDateFormatting('es');

    await Firebase.initializeApp();

    runApp(const GastosFamiliaresApp());
  } catch (e) {
    // Si Firebase falla (común en release mal configurado)
    runApp(
      MaterialApp(
        debugShowCheckedModeBanner: false,
        home: Scaffold(
          backgroundColor: Colors.black,
          body: Center(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                'Error al iniciar Firebase:\n\n$e',
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.white),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class GastosFamiliaresApp extends StatelessWidget {
  const GastosFamiliaresApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Gestión Familiar',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: const Color(0xFF121826),
        primaryColor: const Color(0xFF2D8EFF),
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFF2D8EFF),
          secondary: Color(0xFF2D8EFF),
        ),
        cardColor: const Color(0xFF1C2331),
      ),
      home: const LoginScreen(),
    );
  }
}
